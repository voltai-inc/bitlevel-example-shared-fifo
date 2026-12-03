// SPDX-License-Identifier: Apache-2.0
//
// Environment + reset-output specification for the shared dynamic FIFO
// example. This is part of the fixed harness, not a strengthening lemma.
//
// It carries two things that are specification rather than proof engineering:
//
//   * asm_* : the environment contracts the DUT targets rely on (legal push
//     FIFO IDs, initial-credit legality/stability during reset, no push during
//     reset, and one-hot arbiter grants during reset). These adapt the
//     repository's Jasper Tcl constraints into concurrent SVA.
//   * ast_MAIN_RST_* : the six reset-output target assertions that adapt the
//     repository's Jasper Tcl reset checks. They are part of the target set.
//
// It is bound non-invasively to fifo_top and reads only top-level
// signals, so no DUT/harness edit is required.
module fifo_env #(
    parameter int NumFifos = 3,
    parameter int Depth = 5,
    parameter int NumWritePorts = 2,
    parameter int NumReadPorts = 2,
    localparam int CountWidth = $clog2(Depth + 1)
) (
    input logic clk,
    input logic rst,
    input logic push_sender_in_reset,
    input logic [NumWritePorts-1:0] push_valid,
    input logic [NumWritePorts-1:0][1:0] push_fifo_id,
    input logic [CountWidth-1:0] credit_initial_push,
    input logic [NumReadPorts-1:0][NumFifos-1:0] arb_grant,
    input logic [NumWritePorts-1:0] push_credit,
    input logic [NumFifos-1:0] pop_valid,
    input logic [NumWritePorts-1:0] data_ram_wr_valid,
    input logic [NumReadPorts-1:0] data_ram_rd_addr_valid,
    input logic [NumWritePorts-1:0] ptr_ram_wr_valid,
    input logic [NumReadPorts-1:0] ptr_ram_rd_addr_valid
);
  wire either_rst = rst || push_sender_in_reset;

  // Legal push IDs remain an input-side contract for the strengthening state.
  for (genvar p = 0; p < NumWritePorts; p++) begin : gen_push_assumptions
    asm_PUSH_FIFO_ID_LEGAL: assume property (
        @(posedge clk) disable iff (rst)
        push_valid[p] |-> push_fifo_id[p] < NumFifos
    );
  end

  // Environment assumptions expressed as Tcl constraints in the repository
  // Jasper setup.
  asm_REPO_INITIAL_CREDIT_DURING_RESET: assume property (
      @(posedge clk) either_rst |=>
          (credit_initial_push <= CountWidth'(Depth)) &&
          $stable(credit_initial_push)
  );
  asm_REPO_NO_PUSH_VALID_DURING_RESET: assume property (
      @(posedge clk) either_rst |=> push_valid == '0
  );
  for (genvar p = 0; p < NumReadPorts; p++) begin : gen_reset_arb
    asm_REPO_GRANT_ONEHOT_DURING_RESET: assume property (
        @(posedge clk) either_rst |=> $onehot0(arb_grant[p])
    );
  end

  // Reset-output target assertions adapted from the repository Jasper Tcl setup.
  ast_MAIN_RST_PUSH_CREDIT: assert property (
      @(posedge clk) either_rst |=> push_credit == '0
  );
  ast_MAIN_RST_POP_VALID: assert property (
      @(posedge clk) either_rst |=> pop_valid == '0
  );
  ast_MAIN_RST_DATA_RAM_WR_VALID: assert property (
      @(posedge clk) either_rst |=> data_ram_wr_valid == '0
  );
  ast_MAIN_RST_DATA_RAM_RD_ADDR_VALID: assert property (
      @(posedge clk) either_rst |=> data_ram_rd_addr_valid == '0
  );
  ast_MAIN_RST_PTR_RAM_WR_VALID: assert property (
      @(posedge clk) either_rst |=> ptr_ram_wr_valid == '0
  );
  ast_MAIN_RST_PTR_RAM_RD_ADDR_VALID: assert property (
      @(posedge clk) either_rst |=> ptr_ram_rd_addr_valid == '0
  );
endmodule : fifo_env

bind fifo_top fifo_env #(
    .NumFifos(NumFifos),
    .Depth(Depth),
    .NumWritePorts(NumWritePorts),
    .NumReadPorts(NumReadPorts)
) fifo_env_inst (.*);
