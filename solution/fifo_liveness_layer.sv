// SPDX-License-Identifier: Apache-2.0

// The bitlevel-native names of the DUT and its monitor, as the checker
// defines them.
`ifndef BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT
`define BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT fifo_top
`endif
`ifndef BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR
`define BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR br_fifo_shared_dynamic_ctrl_push_credit_inst.monitor
`endif

// The liveness layer of the shared FIFO example, kept out of the safety
// solution: fifo_checker.sv instantiates it under FIFO_LIVENESS and connects
// it by name (.*), so every input below is a signal of that checker's
// scaffold.  solution/liveness/ defines the macro and lists this file after
// the checker; solution/safety/ does neither.
module fifo_liveness_layer #(
    parameter int NumFifos = 3,
    parameter int NumWritePorts = 1,
    parameter int NumReadPorts = 2,
    parameter int CountWidth = 3,
    parameter int AddrWidth = 3,
    parameter int FifoIdWidth = 2,
    parameter int ScoreboardCountWidth = 3
) (
    input logic clk,
    input logic either_rst,
    input logic [NumFifos-1:0] pop_valid,
    input logic [NumFifos-1:0] pop_ready,
    input logic [NumFifos-1:0] pop_fire,
    input logic [NumFifos-1:0][CountWidth-1:0] ram_items,
    input logic [NumFifos-1:0][AddrWidth-1:0] head,
    input logic [FifoIdWidth-1:0] scoreboard_fifo_id,
    input logic scoreboard_tracking,
    input logic scoreboard_in_output,
    input logic [ScoreboardCountWidth-1:0] scoreboard_remaining
);

  // -------------------------------------------------------------------------
  // Liveness ranking layer (exploratory) — safety lemmas supporting the L2S
  // target of no_deadlock_pop_a: fv_push_vr[fv_wr_port] |-> s_eventually
  // pop_valid[fv_fifo_id].
  //
  // Scope: written for THIS configuration (no staging buffer, 0-latency RAMs,
  // 2 read ports with address-parity port mapping). In it, pop_valid[f] is a
  // one-cycle pulse identical to the pop event, so the rank is a fairness-
  // phase ladder rather than an occupancy countdown:
  //   3 = tracked fifo empty (at most the trigger cycle itself)
  //   2 = nonempty, awaiting consumer readiness   (GF pop_ready[f] fairness)
  //   1 = nonempty + ready => request combinationally up, awaiting grant
  //       (per-(port,fifo) arb grant fairness)
  //   0 = goal (pop_valid[f])
  // The sequential lemma content is the NON-INCREASE of the rank while the
  // obligation is pending (plus the pending->nonempty bridge and the frozen
  // head/port); every fairness event collapses the rank combinationally, so a
  // pending L2S loop cannot contain one. liv_pending mirrors the prophecy
  // obligation state of the compiled liveness automaton on the live trace.
  // -------------------------------------------------------------------------
  localparam int FvPortWidth = br_math::clamped_clog2(NumWritePorts);
  wire [NumWritePorts-1:0] liv_push_vr =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_checker.fv_push_vr;
  wire [FvPortWidth-1:0] liv_wr_port =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_checker.fv_wr_port;
  wire [NumReadPorts-1:0][NumFifos-1:0] liv_arb_request =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.arb_request;
  wire [NumReadPorts-1:0][NumFifos-1:0] liv_arb_grant =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.arb_grant;
  // The tracked fifo is the monitor's fv_fifo_id (same stable free input the
  // scoreboard tracks).
  wire [FifoIdWidth-1:0] liv_fifo_id = scoreboard_fifo_id;
  wire liv_trigger = liv_push_vr[liv_wr_port];
  wire liv_goal = pop_valid[liv_fifo_id];

  logic liv_pending;
  always_ff @(posedge clk) begin
    if (either_rst) begin
      liv_pending <= 1'b0;
    end else if (liv_goal) begin
      liv_pending <= 1'b0;
    end else if (liv_trigger) begin
      liv_pending <= 1'b1;
    end
  end

  wire [1:0] liv_rank =
      liv_goal                          ? 2'd0 :
      (ram_items[liv_fifo_id] == '0)    ? 2'd3 :
      !pop_ready[liv_fifo_id]           ? 2'd2 : 2'd1;

  // Pending obligation keeps the tracked fifo nonempty: occupancy can only
  // drain through pop_valid[f], which discharges the obligation.
  ast_LEM_LIV_PENDING_NONEMPTY: assert property (
      @(posedge clk) disable iff (either_rst)
      liv_pending |-> (ram_items[liv_fifo_id] != '0)
  );
  // Rank never increases while the obligation is pending: occupancy persists
  // (no pop without the goal) and pop_ready holds until a pop (monitor hold
  // assumption), so the phase ladder is monotone.
  ast_LEM_LIV_RANK_NONINC: assert property (
      @(posedge clk) disable iff (either_rst)
      (liv_pending && !liv_goal) |=> (liv_rank <= $past(liv_rank))
  );
  // Grants are never wasted: an arbiter grant to fifo q on any port implies
  // that fifo's request (legal-grant assumption), whose fork gating implies
  // head_valid && pop_ready — so the pop fires that very cycle.
  logic liv_grant_any;
  always_comb begin
    liv_grant_any = 1'b0;
    for (int r = 0; r < NumReadPorts; r++) begin
      liv_grant_any |= liv_arb_grant[r][liv_fifo_id];
    end
  end
  ast_LEM_LIV_GRANT_POPS: assert property (
      @(posedge clk) disable iff (either_rst)
      liv_grant_any |-> pop_valid[liv_fifo_id]
  );
  // Nonempty + consumer-ready raises the request combinationally on the
  // head-parity read port (head_valid == !ram_empty by LEM_STATUS).
  ast_LEM_LIV_REQUEST: assert property (
      @(posedge clk) disable iff (either_rst)
      ((ram_items[liv_fifo_id] != '0) && pop_ready[liv_fifo_id])
          |-> liv_arb_request[head[liv_fifo_id][0]][liv_fifo_id]
  );
  // The head slot (hence the requested port and the arbiter fairness cell)
  // is frozen while nonempty and not popping: the read-selected list is
  // nonempty (LEM_LISTS), so no head bypass; selects rotate only on pops.
  ast_LEM_LIV_HEAD_FROZEN: assert property (
      @(posedge clk) disable iff (either_rst)
      ((ram_items[liv_fifo_id] != '0) && !pop_valid[liv_fifo_id])
          |=> $stable(head[liv_fifo_id])
  );

  // Tracked-item drain liveness (exploratory rank-descent target): the
  // scoreboard's nondeterministically sampled datum is eventually delivered.
  // Unlike no_deadlock_pop_a (discharged by ANY pop of the tracked fifo),
  // this obligation must survive a genuine descent: scoreboard_remaining
  // counts the items ahead and must drain to zero, one fairness-gated pop at
  // a time — the shape where per-step ranking lemmas have real content.
  ast_TRACKED_DRAIN_LIVE: assert property (
      @(posedge clk) disable iff (either_rst)
      scoreboard_tracking |-> s_eventually scoreboard_in_output
  );

  // Descent lemmas for the tracked-item rank (scoreboard_remaining): the
  // rank never increases while the obligation is pending, and strictly
  // decreases on each pop of the tracked fifo. With these as transition
  // constraints, a pending L2S loop containing a pop is a contradiction and
  // a pending loop without pops starves the pop_ready/grant fairness chain
  // (the phase-ladder lemmas above).
  ast_LEM_LIV2_REMAINING_NONINC: assert property (
      @(posedge clk) disable iff (either_rst)
      (scoreboard_tracking && !scoreboard_in_output) |=>
          scoreboard_tracking &&
          (scoreboard_remaining <= $past(scoreboard_remaining))
  );
  ast_LEM_LIV2_DEC_ON_POP: assert property (
      @(posedge clk) disable iff (either_rst)
      (scoreboard_tracking && !scoreboard_in_output &&
       pop_fire[scoreboard_fifo_id]) |=>
          (scoreboard_remaining < $past(scoreboard_remaining))
  );

  // Exact characterization of the rank's motion — the equality forms of the
  // inequality pair above.  In this configuration (HasStagingBuffer == 0) the
  // tracked fifo's only exit event is pop_fire[fifo_id], and the scoreboard
  // decrements remaining by exactly one per exit of an item ahead: frozen off
  // the pop event, unit step on it.  Equality facts prune the IC3 state space
  // harder than the one-sided bounds.
  ast_LEM_LIV2_REMAINING_FROZEN: assert property (
      @(posedge clk) disable iff (either_rst)
      (scoreboard_tracking && !scoreboard_in_output &&
       !pop_fire[scoreboard_fifo_id]) |=>
          scoreboard_tracking &&
          (scoreboard_remaining == $past(scoreboard_remaining))
  );
  ast_LEM_LIV2_DEC_EXACT: assert property (
      @(posedge clk) disable iff (either_rst)
      (scoreboard_tracking && !scoreboard_in_output &&
       pop_fire[scoreboard_fifo_id]) |=>
          (scoreboard_remaining ==
           $past(scoreboard_remaining) - ScoreboardCountWidth'(1))
  );

  // Guards for ast_TRACKED_DRAIN_LIVE's `rank ... -helpful` line (rank_helpful/):
  // which fairness record forces the tracked item's next step.  While the
  // tracked FIFO's consumer is not ready, only its pop_ready record helps;
  // once it is ready, only the grant record of the read port its head maps
  // to (address N reads on port N % 2) helps.  The credit records get no
  // guard.  Each guard implies its record's antecedent (a grant guard implies
  // the request is up, ast_LEM_LIV_REQUEST), so a credit inside it is the
  // grant itself, never an idle monitor's.  Unused by the other configs.
  wire [NumFifos-1:0] h_rdy;
  wire [NumReadPorts-1:0][NumFifos-1:0] h_gnt;
  for (genvar q = 0; q < NumFifos; q++) begin : gen_h_rdy
    assign h_rdy[q] = (scoreboard_fifo_id == FifoIdWidth'(q)) && !pop_ready[q];
  end
  for (genvar p = 0; p < NumReadPorts; p++) begin : gen_h_port
    for (genvar q = 0; q < NumFifos; q++) begin : gen_h_gnt
      assign h_gnt[p][q] = (scoreboard_fifo_id == FifoIdWidth'(q)) && pop_ready[q] &&
                           (head[q][0] == 1'(p));
    end
  end

endmodule : fifo_liveness_layer
