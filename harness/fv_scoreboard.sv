// SPDX-License-Identifier: Apache-2.0

// Data-integrity scoreboard VIP for Bitlevel formal verification, from
// Bitlevel's VIP library. This harness uses its in-order mode.
//
// ---------------------------------------------------------------------------
// Two modes -- ORDER_MODE
// ---------------------------------------------------------------------------
// ORDER_MODE = 0 (IN_ORDER). An arbitrary input beat is
//   selected symbolically, its data and the number of older beats still ahead of
//   it are captured, and the corresponding output beat is checked to carry that
//   data. Simultaneous input chunks are ordered from low to high port index.
//   Single-output only: OUT_CHUNKS == 1 is enforced.
//
//   Catches loss, duplication, corruption AND reordering. Use it wherever the
//   path really is order-preserving, because it is the stronger check.
//
// ORDER_MODE = 1 (OUT_OF_ORDER), for paths that legitimately reorder --
//   e.g. an arbitrated merge of several subordinates' responses, where which
//   source wins a given cycle is the arbiter's business and not a data-integrity
//   question. Supports OUT_CHUNKS > 1.
//
//   Wolper symbolic-value counting rather than a CAM, deliberately: a CAM needs
//   per-entry lemmas to close under induction, while a counter is one register
//   and is 1-inductive on its own. A rigid symbolic VALUE_star is chosen by the
//   solver, and the module counts how many beats carrying that value have gone in
//   but not yet come out. Then:
//
//     out_hits <= outstanding + in_hits    -- nothing came out that did not go in
//     outstanding <= MAX_PENDING           -- and the backlog stays bounded
//
//   The first is the integrity property. It catches CORRUPTION (a value appears
//   that never entered) and DUPLICATION (a value comes out more times than it
//   entered), for every value at once by symmetry over VALUE_star. It is blind to
//   ORDER by construction -- that is the point of the mode.
//
//   LOSS is caught only through the occupancy bound, and only once it
//   accumulates: a dropped beat leaves `outstanding` permanently high, and enough
//   of them push it past MAX_PENDING. A single dropped beat on an otherwise idle
//   path is a liveness property and no safety scoreboard sees it. 
//
// ORDER_MODE = 2 (TAGGED), for paths that reorder ACROSS tags but not within one
//   -- the AXI shape: responses are ordered per ID (A5.3) and free across IDs, so
//   an interconnect merging several subordinates' responses reorders legally while
//   any reordering of one ID's beats is a bug. The tag is a slice of the chunk
//   (TAG_LSB, TAG_WIDTH). Single-output, like IN_ORDER.
//
//   The IN_ORDER tracker restricted to one tag. A rigid symbolic TAG_star (shaped
//   like VALUE_star, below) fixes the tag; a free TRACK_star (like IN_ORDER's)
//   picks one beat carrying it; `remaining` counts only the beats of THAT tag
//   still ahead of it, so beats of other tags may overtake it freely, and the
//   next TAG_star beat out once it is at the front must carry its data. By
//   symmetry over both, that covers every beat of every tag. One tag counter and
//   one tracker: no CAM, no per-tag state, so it stays induction-friendly.
//
//   Catches CORRUPTION, DUPLICATION, REORDERING WITHIN A TAG and LOSS of a beat
//   that a later same-tag beat overtakes -- the delivery claim OUT_OF_ORDER mode
//   cannot make -- and, through tag_no_phantom_a, a beat leaving with a tag none of
//   the outstanding beats carries. Like IN_ORDER it is blind to a lost beat that
//   nothing follows (a liveness property), and to reordering ACROSS tags, by design.
//
// ---------------------------------------------------------------------------
// The symbolic signals, and why they are shaped the way they are
// ---------------------------------------------------------------------------
// Two different kinds of symbolic choice live here, and they need two different
// encodings:
//
//   TRACK_star / TRACK_PORT_star (IN_ORDER) are UNDRIVEN ON PURPOSE -- declared
//   and never assigned (except the IN_CHUNKS == 1 tie-off of TRACK_PORT_star),
//   so bitlevel models them as free primary inputs, re-chosen every cycle. That
//   per-cycle freedom is the mechanism: the solver picks which beat to start
//   tracking, so proving the single symbolic case proves every case. This is the
//   symbolic_request_tracker pattern.
//
//   VALUE_star (OUT_OF_ORDER) is instead a rigid symbolic CONSTANT: a register
//   with no reset and no initializer whose only assignment is a self-hold
//   (`VALUE_star <= VALUE_star`). Its initial value is non-deterministic and the
//   transition relation carries it forward unchanged, so it is constant-but-
//   arbitrary by construction, with no stability assumption for the solver to
//   carry. The counting argument needs one value fixed for all time; a free
//   input would let the tracked value change under the counter.
//
// Do not "fix" either shape. An undriven checker wire is normally a bug --
// bitlevel models it as a `_bl_nd_pi` free input, which silently turns properties
// over it into trivial passes (the same hole bitlevel's default strict XMR mode
// closes for a mistyped cross-module reference). Here it is the intended
// semantics, and it is load-bearing: driving these
// to a constant would collapse the proof to one concrete beat or one concrete
// value. Equally, VALUE_star's self-hold is mandatory -- a register that is never
// assigned at all is modeled as a per-cycle free input, not as a constant.
//
// ---------------------------------------------------------------------------
// Dual clock
// ---------------------------------------------------------------------------
// In dual-clock mode, BR_SCOREBOARD_DUAL_CLOCK names the verification clock that
// serializes incoming and outgoing events; incoming_clk and outgoing_clk must be
// glitch-free gated copies of it.  The explicit clk port is used
// for single-clock instantiations.
`include "fv_macros.svh"

module fv_scoreboard #(
    parameter int CHUNK_WIDTH = 1,
    parameter int IN_CHUNKS = 1,
    parameter int OUT_CHUNKS = 1,
    parameter bit SINGLE_CLOCK = 1,
    parameter int MAX_PENDING = 1,
    // 0 = IN_ORDER (OUT_CHUNKS must be 1),
    // 1 = OUT_OF_ORDER (Wolper symbolic-value counting),
    // 2 = TAGGED (in order within a tag, free across tags; OUT_CHUNKS must be 1).
    // See the header.
    parameter int ORDER_MODE = 0,
    // TAGGED only: the tag is chunk[TAG_LSB +: TAG_WIDTH] -- e.g. the AXI ID field of
    // a response payload.  Ignored by the other modes.
    parameter int TAG_LSB = 0,
    parameter int TAG_WIDTH = 1,
    // From any state with occupancy <= MAX_PENDING one step grows occupancy by
    // at most IN_CHUNKS, so MAX_PENDING + IN_CHUNKS must be representable: the
    // first excursion past MAX_PENDING is then visible to occupancy_range_a
    // rather than wrapping modulo 2^CountWidth back into range. (Underflow on a
    // pop from 0 wraps to 2^CountWidth-1 >= MAX_PENDING + IN_CHUNKS, also
    // visible.)
    localparam int CountWidth = $clog2(MAX_PENDING + IN_CHUNKS + 1),
    localparam int PortWidth = (IN_CHUNKS > 1) ? $clog2(IN_CHUNKS) : 1,
    // The OUT_OF_ORDER counter needs headroom on BOTH sides: `outstanding` may be
    // at MAX_PENDING and still take IN_CHUNKS hits in one step, and the
    // no-phantom comparison forms `outstanding + in_hits`, which must not wrap
    // before the assertion that would have caught the wrap gets to evaluate.
    // OUT_CHUNKS is included so out_hits is representable in the same width.
    localparam int OooWidth = $clog2(MAX_PENDING + IN_CHUNKS + OUT_CHUNKS + 1)
) (
    input logic clk,
    input logic incoming_clk,
    input logic outgoing_clk,
    input logic rstN,
    input logic [IN_CHUNKS-1:0] incoming_vld,
    input logic [CHUNK_WIDTH*IN_CHUNKS-1:0] incoming_data,
    // OUT_CHUNKS > 1 only in OUT_OF_ORDER mode. `[0:0]` accepts a scalar
    // connection for single-output instantiations.
    input logic [OUT_CHUNKS-1:0] outgoing_vld,
    input logic [CHUNK_WIDTH*OUT_CHUNKS-1:0] outgoing_data
);
  // Active-low at the port; active-high internally, which is what the FV_* macros take.
  logic rst;
  assign rst = !rstN;

`ifdef BR_SCOREBOARD_DUAL_CLOCK
  wire verification_clk = SINGLE_CLOCK ? clk : `BR_SCOREBOARD_DUAL_CLOCK;
`else
  wire verification_clk = clk;
`endif

  logic [IN_CHUNKS-1:0] dual_incoming_vld;
  logic [CHUNK_WIDTH*IN_CHUNKS-1:0] dual_incoming_data;
  logic [OUT_CHUNKS-1:0] dual_outgoing_vld;
  logic [CHUNK_WIDTH*OUT_CHUNKS-1:0] dual_outgoing_data;
  logic dual_incoming_toggle;
  logic dual_outgoing_toggle;
  logic dual_incoming_seen;
  logic dual_outgoing_seen;
  wire dual_incoming_clock_event = dual_incoming_toggle != dual_incoming_seen;
  wire dual_outgoing_clock_event = dual_outgoing_toggle != dual_outgoing_seen;
  wire [IN_CHUNKS-1:0] incoming_event =
      SINGLE_CLOCK ? incoming_vld :
          (dual_incoming_vld & {IN_CHUNKS{dual_incoming_clock_event}});
  wire [CHUNK_WIDTH*IN_CHUNKS-1:0] effective_incoming_data =
      SINGLE_CLOCK ? incoming_data : dual_incoming_data;
  wire [OUT_CHUNKS-1:0] outgoing_event = SINGLE_CLOCK ? outgoing_vld :
      (dual_outgoing_vld & {OUT_CHUNKS{dual_outgoing_clock_event}});
  wire [CHUNK_WIDTH*OUT_CHUNKS-1:0] effective_outgoing_data =
      SINGLE_CLOCK ? outgoing_data : dual_outgoing_data;

  // Each derived-clock edge toggles a source-domain event bit and captures the
  // transfer payload. The verification clock consumes a changed toggle on its
  // following edge. This avoids sampling a newly-risen gated clock as data on
  // the same edge (which observes its pre-edge low value), while preserving
  // source-only, destination-only, and simultaneous event ordering.
  if (!SINGLE_CLOCK) begin : gen_dual_clock_event_capture
    always_ff @(posedge incoming_clk) begin
      if (rst) begin
        dual_incoming_vld <= '0;
        dual_incoming_data <= '0;
        dual_incoming_toggle <= 1'b0;
      end else begin
        dual_incoming_vld <= incoming_vld;
        dual_incoming_data <= incoming_data;
        dual_incoming_toggle <= !dual_incoming_toggle;
      end
    end
    always_ff @(posedge outgoing_clk) begin
      if (rst) begin
        dual_outgoing_vld <= '0;
        dual_outgoing_data <= '0;
        dual_outgoing_toggle <= 1'b0;
      end else begin
        dual_outgoing_vld <= outgoing_vld;
        dual_outgoing_data <= outgoing_data;
        dual_outgoing_toggle <= !dual_outgoing_toggle;
      end
    end
    always_ff @(posedge verification_clk) begin
      if (rst) begin
        dual_incoming_seen <= 1'b0;
        dual_outgoing_seen <= 1'b0;
      end else begin
        dual_incoming_seen <= dual_incoming_toggle;
        dual_outgoing_seen <= dual_outgoing_toggle;
      end
    end
  end else begin : gen_single_clock_event_tieoff
    assign dual_incoming_vld = '0;
    assign dual_incoming_data = '0;
    assign dual_outgoing_vld = '0;
    assign dual_outgoing_data = '0;
    assign dual_incoming_toggle = 1'b0;
    assign dual_outgoing_toggle = 1'b0;
    assign dual_incoming_seen = 1'b0;
    assign dual_outgoing_seen = 1'b0;
  end

  // ==========================================================================
  // ORDER_MODE = 0 -- IN_ORDER.
  // ==========================================================================
  if (ORDER_MODE == 0) begin : gen_in_order
    logic [CountWidth-1:0] occupancy;
    logic [CountWidth-1:0] remaining;
    logic [CHUNK_WIDTH-1:0] tracked_data;
    logic tracking;

    // Undriven on purpose -- the solver chooses the tracked beat. See the header.
    wire TRACK_star;
    wire [PortWidth-1:0] TRACK_PORT_star;
    if (IN_CHUNKS == 1) begin : gen_single_input_port
      assign TRACK_PORT_star = '0;
    end

    // Single-output mode, so there is exactly one outgoing lane.
    wire out_event = outgoing_event[0];

    logic [CHUNK_WIDTH-1:0] selected_incoming_data;
    logic [CountWidth-1:0] older_incoming_count;
    always_comb begin
      selected_incoming_data = '0;
      older_incoming_count = '0;
      for (int i = 0; i < IN_CHUNKS; i++) begin
        if (TRACK_PORT_star == PortWidth'(i)) begin
          selected_incoming_data = effective_incoming_data[i*CHUNK_WIDTH+:CHUNK_WIDTH];
        end
        if (i < TRACK_PORT_star) begin
          older_incoming_count += CountWidth'(incoming_event[i]);
        end
      end
    end

    wire select_beat = (TRACK_PORT_star < IN_CHUNKS) &&
        incoming_event[TRACK_PORT_star] && TRACK_star && !tracking;
    wire immediate_delivery = select_beat && out_event &&
        (occupancy == '0) && (older_incoming_count == '0);
    wire tracked_delivery = tracking && out_event && (remaining == '0);
    wire [CountWidth-1:0] incoming_count = CountWidth'($countones(incoming_event));

    always_ff @(posedge verification_clk) begin
      if (rst) begin
        occupancy <= '0;
        remaining <= '0;
        tracked_data <= '0;
        tracking <= 1'b0;
      end else begin
        occupancy <= occupancy + incoming_count - CountWidth'(out_event);

        if (select_beat) begin
          tracked_data <= selected_incoming_data;
          tracking <= !immediate_delivery;
          remaining <= occupancy + older_incoming_count - CountWidth'(out_event);
        end else if (tracking && out_event) begin
          if (remaining == '0) begin
            tracking <= 1'b0;
          end else begin
            remaining <= remaining - CountWidth'(1);
          end
        end
      end
    end

    `FV_ASSERT(data_order_a,
               (immediate_delivery || tracked_delivery) |->
                   (effective_outgoing_data[CHUNK_WIDTH-1:0] ==
                    (immediate_delivery ? selected_incoming_data : tracked_data)),
               verification_clk, rst)
    // Paired with the CountWidth headroom above: this is the canary that the
    // tracker never wrapped, so a bench must never assume it away.
    `FV_ASSERT(occupancy_range_a, occupancy <= MAX_PENDING, verification_clk, rst)

    // Reachability covers witnessing the tracker paths and the range-assertion
    // boundary. These are diagnostic only; assert campaigns exclude them.
    `FV_COVER(select_beat_c, select_beat, verification_clk, rst)
    `FV_COVER(tracked_delivery_c, tracked_delivery, verification_clk, rst)
    `FV_COVER(immediate_delivery_c, immediate_delivery, verification_clk, rst)
    `FV_COVER(occupancy_max_c, occupancy == MAX_PENDING, verification_clk, rst)
    `FV_COVER(select_beat_nonempty_c, select_beat && (occupancy != '0), verification_clk, rst)

    if (IN_CHUNKS > 1) begin : gen_multi_input_covers
      `FV_COVER(incoming_multi_chunk_c, $countones(incoming_event) > 1, verification_clk, rst)
      `FV_COVER(select_beat_older_c, select_beat && (older_incoming_count != '0),
                verification_clk, rst)
    end

  // ==========================================================================
  // ORDER_MODE = 1 -- OUT_OF_ORDER, Wolper symbolic-value counting.
  //
  // `outstanding` is how many beats carrying VALUE_star have entered and not yet
  // left.  One register, 1-inductive on its own -- which is the whole reason this
  // is a counter and not a CAM.
  // ==========================================================================
  end else if (ORDER_MODE == 1) begin : gen_ooo
    // A rigid symbolic constant: an uninitialized register whose only assignment
    // is a self-hold, so the initial value is non-deterministic and the
    // transition relation carries it forward unchanged.  The solver picks one
    // value and the proof then holds for every value by symmetry -- with no
    // stability assumption for the solver to carry.
    reg [CHUNK_WIDTH-1:0] VALUE_star;
    always_ff @(posedge verification_clk) VALUE_star <= VALUE_star;

    logic [OooWidth-1:0] outstanding;
    logic [IN_CHUNKS-1:0] in_hit;
    logic [OUT_CHUNKS-1:0] out_hit;

    always_comb begin
      for (int i = 0; i < IN_CHUNKS; i++) begin
        in_hit[i] = incoming_event[i] &&
            (effective_incoming_data[i*CHUNK_WIDTH+:CHUNK_WIDTH] == VALUE_star);
      end
      for (int j = 0; j < OUT_CHUNKS; j++) begin
        out_hit[j] = outgoing_event[j] &&
            (effective_outgoing_data[j*CHUNK_WIDTH+:CHUNK_WIDTH] == VALUE_star);
      end
    end

    wire [OooWidth-1:0] in_hits = OooWidth'($countones(in_hit));
    wire [OooWidth-1:0] out_hits = OooWidth'($countones(out_hit));
    // One bit wider than the counter so the sum cannot wrap before
    // no_phantom_a -- the assertion that would report the wrap -- evaluates.
    wire [OooWidth:0] available = {1'b0, outstanding} + {1'b0, in_hits};

    always_ff @(posedge verification_clk) begin
      if (rst) outstanding <= '0;
      else outstanding <= outstanding + in_hits - out_hits;
    end

    // THE integrity property. A beat carrying VALUE_star left without a matching
    // one having entered, which is corruption (a value appeared from nowhere) or
    // duplication (it left more often than it entered). Quantified over every
    // value by VALUE_star's symmetry. Says nothing about ORDER -- by design.
    `FV_ASSERT(no_phantom_a, {1'b0, out_hits} <= available, verification_clk, rst)
    // The backlog canary, and the only way this mode sees LOSS: a dropped beat
    // leaves outstanding permanently high, and enough of them breach the bound.
    `FV_ASSERT(occupancy_range_a, outstanding <= MAX_PENDING, verification_clk, rst)

    // Reachability. Without these the mode could pass vacuously by never matching
    // VALUE_star at all -- the dominant failure mode of a counting scoreboard.
    `FV_COVER(in_hit_c, |in_hit, verification_clk, rst)
    `FV_COVER(out_hit_c, |out_hit, verification_clk, rst)
    `FV_COVER(in_and_out_hit_c, (|in_hit) && (|out_hit), verification_clk, rst)
    `FV_COVER(outstanding_nonzero_c, outstanding != '0, verification_clk, rst)
    `FV_COVER(outstanding_max_c, outstanding == MAX_PENDING, verification_clk, rst)

    if (IN_CHUNKS > 1) begin : gen_multi_input_covers
      `FV_COVER(multi_in_hit_c, $countones(in_hit) > 1, verification_clk, rst)
    end
    if (OUT_CHUNKS > 1) begin : gen_multi_output_covers
      `FV_COVER(multi_out_hit_c, $countones(out_hit) > 1, verification_clk, rst)
    end

  // ==========================================================================
  // ORDER_MODE = 2 -- TAGGED: IN_ORDER within each tag, free across tags.
  // ==========================================================================
  end else begin : gen_tagged
    // The tag, rigid and symbolic, shaped exactly as VALUE_star (see the header).
    reg [TAG_WIDTH-1:0] TAG_star;
    always_ff @(posedge verification_clk) TAG_star <= TAG_star;
    // The tracked beat among those carrying TAG_star, free per cycle as in IN_ORDER.
    wire TRACK_star;
    wire [PortWidth-1:0] TRACK_PORT_star;
    if (IN_CHUNKS == 1) begin : gen_single_input_port
      assign TRACK_PORT_star = '0;
    end

    logic [CountWidth-1:0] occupancy;      // every beat in flight, any tag
    logic [CountWidth-1:0] tag_occupancy;  // the TAG_star beats in flight
    logic [CountWidth-1:0] remaining;      // TAG_star beats still ahead of the tracked one
    logic [CHUNK_WIDTH-1:0] tracked_data;
    logic tracking;

    wire out_event = outgoing_event[0];
    wire [CHUNK_WIDTH-1:0] out_data = effective_outgoing_data[CHUNK_WIDTH-1:0];
    wire out_tagged = out_event && (out_data[TAG_LSB+:TAG_WIDTH] == TAG_star);

    logic [IN_CHUNKS-1:0] in_tagged;
    logic [CHUNK_WIDTH-1:0] selected_incoming_data;
    logic [CountWidth-1:0] older_tagged_count;
    always_comb begin
      selected_incoming_data = '0;
      older_tagged_count = '0;
      for (int i = 0; i < IN_CHUNKS; i++) begin
        in_tagged[i] = incoming_event[i] &&
            (effective_incoming_data[i*CHUNK_WIDTH+TAG_LSB+:TAG_WIDTH] == TAG_star);
      end
      for (int i = 0; i < IN_CHUNKS; i++) begin
        if (TRACK_PORT_star == PortWidth'(i)) begin
          selected_incoming_data = effective_incoming_data[i*CHUNK_WIDTH+:CHUNK_WIDTH];
        end
        // Simultaneous chunks are ordered low index first, as in IN_ORDER.
        if (i < TRACK_PORT_star) older_tagged_count += CountWidth'(in_tagged[i]);
      end
    end
    wire [CountWidth-1:0] in_tagged_count = CountWidth'($countones(in_tagged));

    wire select_beat = (TRACK_PORT_star < IN_CHUNKS) && in_tagged[TRACK_PORT_star] &&
        TRACK_star && !tracking;
    wire immediate_delivery = select_beat && out_tagged &&
        (tag_occupancy == '0) && (older_tagged_count == '0);
    wire tracked_delivery = tracking && out_tagged && (remaining == '0);

    always_ff @(posedge verification_clk) begin
      if (rst) begin
        occupancy <= '0;
        tag_occupancy <= '0;
        remaining <= '0;
        tracked_data <= '0;
        tracking <= 1'b0;
      end else begin
        occupancy <= occupancy + CountWidth'($countones(incoming_event)) - CountWidth'(out_event);
        tag_occupancy <= tag_occupancy + in_tagged_count - CountWidth'(out_tagged);
        if (select_beat) begin
          tracked_data <= selected_incoming_data;
          tracking <= !immediate_delivery;
          remaining <= tag_occupancy + older_tagged_count - CountWidth'(out_tagged);
        end else if (tracking && out_tagged) begin
          if (remaining == '0) tracking <= 1'b0;
          else remaining <= remaining - CountWidth'(1);
        end
      end
    end

    // The tracked beat is the next TAG_star beat out once it reaches the front of
    // its tag: data intact, nothing of its own tag overtaking it.
    `FV_ASSERT(data_order_a,
               (immediate_delivery || tracked_delivery) |->
                   (out_data == (immediate_delivery ? selected_incoming_data : tracked_data)),
               verification_clk, rst)
    // No beat leaves with a tag none of the beats in flight (or entering now) carries.
    `FV_ASSERT(tag_no_phantom_a, out_tagged |-> ((tag_occupancy + in_tagged_count) != '0),
               verification_clk, rst)
    // The tracker-wrap canary, as in IN_ORDER.
    `FV_ASSERT(occupancy_range_a, occupancy <= MAX_PENDING, verification_clk, rst)

    `FV_COVER(select_beat_c, select_beat, verification_clk, rst)
    `FV_COVER(tracked_delivery_c, tracked_delivery, verification_clk, rst)
    `FV_COVER(immediate_delivery_c, immediate_delivery, verification_clk, rst)
    `FV_COVER(occupancy_max_c, occupancy == MAX_PENDING, verification_clk, rst)
    // The point of the mode, witnessed: a beat of ANOTHER tag leaves while the tracked
    // beat is still in flight, i.e. the path really does reorder across tags.  Without
    // it, TAGGED mode would be passing on a path that IN_ORDER would also pass.
    `FV_COVER(cross_tag_overtake_c, tracking && out_event && !out_tagged,
              verification_clk, rst)
    // ... and the tracked beat then delivered behind a same-tag predecessor.
    `FV_COVER(tracked_behind_same_tag_c, select_beat && (tag_occupancy != '0),
              verification_clk, rst)
    if (IN_CHUNKS > 1) begin : gen_multi_input_covers
      `FV_COVER(select_beat_older_c, select_beat && (older_tagged_count != '0),
                verification_clk, rst)
    end
  end

  if (!SINGLE_CLOCK) begin : gen_dual_clock_covers
    `FV_COVER(dual_incoming_capture_c, dual_incoming_clock_event && |dual_incoming_vld,
              verification_clk, rst)
    `FV_COVER(dual_simultaneous_event_c,
              dual_incoming_clock_event && dual_outgoing_clock_event, verification_clk, rst)
  end

  // ==========================================================================
  // Parameter legality
  //
  // Elaboration-time only.  Guarded generate + $error rather than an
  // `initial assert`, so that the check does not depend on immediate assertions
  // being enabled -- formal benches commonly define BR_DISABLE_ASSERT_IMM, which
  // is exactly the case where a silently-illegal parameterization would matter.
  // ==========================================================================
  if (IN_CHUNKS < 1) begin : gen_bad_in_chunks
    `FV_CONFIG_ERROR(fv_scoreboard__IN_CHUNKS_must_be_at_least_1,
                     "fv_scoreboard: IN_CHUNKS must be >= 1")
  end
  if (!((ORDER_MODE == 0) || (ORDER_MODE == 1) || (ORDER_MODE == 2))) begin : gen_bad_order_mode
    `FV_CONFIG_ERROR(fv_scoreboard__ORDER_MODE_must_be_0_1_or_2,
                     "fv_scoreboard: ORDER_MODE must be 0 (IN_ORDER), 1 (OUT_OF_ORDER) or 2 (TAGGED)")
  end
  if (((ORDER_MODE == 0) || (ORDER_MODE == 2)) && (OUT_CHUNKS != 1)) begin : gen_bad_out_chunks
    `FV_CONFIG_ERROR(fv_scoreboard__IN_ORDER_and_TAGGED_modes_require_OUT_CHUNKS_1_use_ORDER_MODE_1,
                     "fv_scoreboard: IN_ORDER and TAGGED modes require OUT_CHUNKS == 1; use ORDER_MODE = 1")
  end
  if ((ORDER_MODE == 2) && ((TAG_WIDTH < 1) || (TAG_LSB < 0) || (TAG_LSB + TAG_WIDTH > CHUNK_WIDTH)))
  begin : gen_bad_tag
    `FV_CONFIG_ERROR(fv_scoreboard__TAGGED_mode_needs_1_at_most_TAG_WIDTH_and_the_tag_inside_the_chunk,
                     "fv_scoreboard: TAGGED mode needs 1 <= TAG_WIDTH and the tag inside the chunk")
  end
  if (OUT_CHUNKS < 1) begin : gen_bad_out_chunks_zero
    `FV_CONFIG_ERROR(fv_scoreboard__OUT_CHUNKS_must_be_at_least_1,
                     "fv_scoreboard: OUT_CHUNKS must be >= 1")
  end
  if (MAX_PENDING < 1) begin : gen_bad_max_pending
    `FV_CONFIG_ERROR(fv_scoreboard__MAX_PENDING_must_be_at_least_1,
                     "fv_scoreboard: MAX_PENDING must be >= 1")
  end
  if (CHUNK_WIDTH < 1) begin : gen_bad_chunk_width
    `FV_CONFIG_ERROR(fv_scoreboard__CHUNK_WIDTH_must_be_at_least_1,
                     "fv_scoreboard: CHUNK_WIDTH must be >= 1")
  end
  // SINGLE_CLOCK needs no check: it is declared `parameter bit`, so no other
  // value is representable.

endmodule : fv_scoreboard
