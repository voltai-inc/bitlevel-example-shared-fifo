// SPDX-License-Identifier: Apache-2.0

// Bitlevel-native compatibility model for the single-output uses of Jasper's
// scoreboard VIP in this repository. An arbitrary input beat is selected, its
// data and number of older beats are captured, and the corresponding output is
// checked. Simultaneous input chunks are ordered from low to high port index.
//
// In dual-clock mode, BR_SCOREBOARD_DUAL_CLOCK names the verification clock
// that serializes incoming and outgoing events. incoming_clk and outgoing_clk
// must be glitch-free gated copies of it. The explicit clk port is retained
// for the repository's single-clock instantiations.
`include "br_asserts.svh"

module jasper_scoreboard_3 #(
    parameter int CHUNK_WIDTH = 1,
    parameter int IN_CHUNKS = 1,
    parameter int OUT_CHUNKS = 1,
    parameter bit SINGLE_CLOCK = 1,
    parameter int MAX_PENDING = 1,
    // From any state with occupancy <= MAX_PENDING one step grows occupancy by
    // at most IN_CHUNKS, so MAX_PENDING + IN_CHUNKS must be representable: the
    // first excursion past MAX_PENDING is then visible to occupancy_range_a
    // rather than wrapping modulo 2^CountWidth back into range. (Underflow on a
    // pop from 0 wraps to 2^CountWidth-1 >= MAX_PENDING + IN_CHUNKS, also
    // visible.)
    localparam int CountWidth = $clog2(MAX_PENDING + IN_CHUNKS + 1),
    localparam int PortWidth = (IN_CHUNKS > 1) ? $clog2(IN_CHUNKS) : 1
) (
    input logic clk,
    input logic incoming_clk,
    input logic outgoing_clk,
    input logic rstN,
    input logic [IN_CHUNKS-1:0] incoming_vld,
    input logic [CHUNK_WIDTH*IN_CHUNKS-1:0] incoming_data,
    input logic outgoing_vld,
    input logic [CHUNK_WIDTH*OUT_CHUNKS-1:0] outgoing_data
);
  logic rst;
  assign rst = !rstN;

`ifdef BR_SCOREBOARD_DUAL_CLOCK
  wire verification_clk = SINGLE_CLOCK ? clk : `BR_SCOREBOARD_DUAL_CLOCK;
`else
  wire verification_clk = clk;
`endif

  logic [CountWidth-1:0] occupancy;
  logic [CountWidth-1:0] remaining;
  logic [CHUNK_WIDTH-1:0] tracked_data;
  logic tracking;
  logic [IN_CHUNKS-1:0] dual_incoming_vld;
  logic [CHUNK_WIDTH*IN_CHUNKS-1:0] dual_incoming_data;
  logic dual_outgoing_vld;
  logic [CHUNK_WIDTH*OUT_CHUNKS-1:0] dual_outgoing_data;
  logic dual_incoming_toggle;
  logic dual_outgoing_toggle;
  logic dual_incoming_seen;
  logic dual_outgoing_seen;
  wire TRACK_star;
  wire [PortWidth-1:0] TRACK_PORT_star;
  if (IN_CHUNKS == 1) begin : gen_single_input_port
    assign TRACK_PORT_star = '0;
  end
  wire dual_incoming_clock_event = dual_incoming_toggle != dual_incoming_seen;
  wire dual_outgoing_clock_event = dual_outgoing_toggle != dual_outgoing_seen;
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
  wire [IN_CHUNKS-1:0] incoming_event =
      SINGLE_CLOCK ? incoming_vld :
          (dual_incoming_vld & {IN_CHUNKS{dual_incoming_clock_event}});
  wire [CHUNK_WIDTH*IN_CHUNKS-1:0] effective_incoming_data =
      SINGLE_CLOCK ? incoming_data : dual_incoming_data;
  wire outgoing_event = SINGLE_CLOCK ? outgoing_vld :
      (dual_outgoing_vld && dual_outgoing_clock_event);
  wire [CHUNK_WIDTH*OUT_CHUNKS-1:0] effective_outgoing_data =
      SINGLE_CLOCK ? outgoing_data : dual_outgoing_data;
  wire select_beat = (TRACK_PORT_star < IN_CHUNKS) &&
      incoming_event[TRACK_PORT_star] && TRACK_star && !tracking;
  wire immediate_delivery = select_beat && outgoing_event &&
      (occupancy == '0) && (older_incoming_count == '0);
  wire tracked_delivery = tracking && outgoing_event && (remaining == '0);
  wire [CountWidth-1:0] incoming_count = CountWidth'($countones(incoming_event));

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
        dual_outgoing_vld <= 1'b0;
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
    assign dual_outgoing_vld = 1'b0;
    assign dual_outgoing_data = '0;
    assign dual_incoming_toggle = 1'b0;
    assign dual_outgoing_toggle = 1'b0;
    assign dual_incoming_seen = 1'b0;
    assign dual_outgoing_seen = 1'b0;
  end

  always_ff @(posedge verification_clk) begin
    if (rst) begin
      occupancy <= '0;
      remaining <= '0;
      tracked_data <= '0;
      tracking <= 1'b0;
    end else begin
      occupancy <= occupancy + incoming_count - CountWidth'(outgoing_event);

      if (select_beat) begin
        tracked_data <= selected_incoming_data;
        tracking <= !immediate_delivery;
        remaining <= occupancy + older_incoming_count - CountWidth'(outgoing_event);
      end else if (tracking && outgoing_event) begin
        if (remaining == '0) begin
          tracking <= 1'b0;
        end else begin
          remaining <= remaining - CountWidth'(1);
        end
      end
    end
  end

  `BR_ASSERT_CR(data_order_a,
                (immediate_delivery || tracked_delivery) |->
                    (effective_outgoing_data[CHUNK_WIDTH-1:0] ==
                     (immediate_delivery ? selected_incoming_data : tracked_data)),
                verification_clk, rst)
  `BR_ASSERT_CR(occupancy_range_a, occupancy <= MAX_PENDING,
                verification_clk, rst)

  // Reachability covers witnessing the tracker paths and the range-assertion
  // boundary. These are diagnostic only; assert campaigns exclude them.
  `BR_COVER_CR(select_beat_c, select_beat, verification_clk, rst)
  `BR_COVER_CR(tracked_delivery_c, tracked_delivery, verification_clk, rst)
  `BR_COVER_CR(immediate_delivery_c, immediate_delivery, verification_clk, rst)
  `BR_COVER_CR(occupancy_max_c, occupancy == MAX_PENDING, verification_clk, rst)
  `BR_COVER_CR(select_beat_nonempty_c, select_beat && (occupancy != '0),
               verification_clk, rst)

  if (IN_CHUNKS > 1) begin : gen_multi_input_covers
    `BR_COVER_CR(incoming_multi_chunk_c, $countones(incoming_event) > 1,
                 verification_clk, rst)
    `BR_COVER_CR(select_beat_older_c,
                 select_beat && (older_incoming_count != '0),
                 verification_clk, rst)
  end

  if (!SINGLE_CLOCK) begin : gen_dual_clock_covers
    `BR_COVER_CR(dual_incoming_capture_c,
                 dual_incoming_clock_event && |dual_incoming_vld,
                 verification_clk, rst)
    `BR_COVER_CR(dual_simultaneous_event_c,
                 dual_incoming_clock_event && dual_outgoing_clock_event,
                 verification_clk, rst)
  end

  initial begin
    assert (IN_CHUNKS >= 1);
    assert (OUT_CHUNKS == 1);
    assert (SINGLE_CLOCK inside {0, 1});
    assert (MAX_PENDING >= 1);
  end
endmodule : jasper_scoreboard_3
