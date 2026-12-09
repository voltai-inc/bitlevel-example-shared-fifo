// SPDX-License-Identifier: Apache-2.0

// jasper_scoreboard_3: a stand-in that delegates to Bitlevel's scoreboard.
//
// Why this module exists: upstream's FPV monitor
// (bedrock-rtl/rtl/br_fifo_shared_dynamic_basic_fpv_monitor.sv) checks data
// integrity by instantiating `jasper_scoreboard_3`, a scoreboard that is not
// part of bedrock-rtl. Upstream's monitors are copied here unchanged, so
// something must supply a module of that name or the monitor does not
// elaborate. This wrapper supplies it, with the parameters and ports that
// instantiation uses, and delegates to fv_scoreboard (fv_scoreboard.sv), the
// data-integrity scoreboard from Bitlevel's VIP library.
//
// What it checks: fv_scoreboard in its in-order mode (ORDER_MODE = 0), matching
// the monitor's own comment, "data pushed to same FIFO should be in order". A
// symbolically chosen beat must leave with the data it entered with, after
// exactly the beats that entered before it (data_order_a), and no more than
// MAX_PENDING beats are ever in flight (occupancy_range_a). That catches lost,
// duplicated, corrupted and reordered data.
//
// Its checks appear under this instance as u_scoreboard.gen_in_order.*.
module jasper_scoreboard_3 #(
    parameter int CHUNK_WIDTH = 1,
    parameter int IN_CHUNKS = 1,
    parameter int OUT_CHUNKS = 1,
    parameter bit SINGLE_CLOCK = 1,
    parameter int MAX_PENDING = 1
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

  fv_scoreboard #(
      .CHUNK_WIDTH (CHUNK_WIDTH),
      .IN_CHUNKS   (IN_CHUNKS),
      .OUT_CHUNKS  (OUT_CHUNKS),
      .SINGLE_CLOCK(SINGLE_CLOCK),
      .MAX_PENDING (MAX_PENDING),
      .ORDER_MODE  (0)
  ) u_scoreboard (
      .clk          (clk),
      .incoming_clk (incoming_clk),
      .outgoing_clk (outgoing_clk),
      .rstN         (rstN),
      .incoming_vld (incoming_vld),
      .incoming_data(incoming_data),
      .outgoing_vld (outgoing_vld),
      .outgoing_data(outgoing_data)
  );

endmodule : jasper_scoreboard_3
