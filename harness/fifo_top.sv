// SPDX-License-Identifier: Apache-2.0

// Harness: br_fifo_shared_dynamic_ctrl_push_credit_ext_arbiter at the
// parameters of upstream's br_fifo_shared_dynamic_ctrl_push_credit_ext_arbiter_test_port.
module fifo_top (
    input logic                  clk,
    input logic                  rst,
    input logic                  push_sender_in_reset,
    input logic                  push_credit_stall,
    input logic                  push_valid_0,
    input logic                  push_valid_1,
    input logic                  push_data_0,
    input logic                  push_data_1,
    input logic [1:0]            push_fifo_id_0,
    input logic [1:0]            push_fifo_id_1,
    input logic [2:0]            credit_initial_push,
    input logic [2:0]            credit_withhold_push,
    input logic [2:0]            pop_ready,
    input logic [1:0][2:0]       arb_grant
);
  localparam int NumFifos = 3;
  localparam int Depth = 5;
  localparam int Width = 1;
  localparam int NumWritePorts = 2;
  localparam int NumReadPorts = 2;
  localparam int NumLinkedListsPerFifo = 2;
  localparam int StagingBufferDepth = 1;
  localparam bit RegisterPopOutputs = 0;
  localparam bit RegisterDeallocation = 0;
  localparam bit RegisterPushOutputs = 0;
  localparam int DataRamAddressDepthStages = 0;
  localparam int DataRamReadDataDepthStages = 0;
  localparam int DataRamReadDataWidthStages = 0;
  localparam int PointerRamAddressDepthStages = 0;
  localparam int PointerRamReadDataDepthStages = 0;
  localparam int PointerRamReadDataWidthStages = 0;
  localparam int AddrWidth = $clog2(Depth);

  logic [NumWritePorts-1:0] push_valid;
  logic [NumWritePorts-1:0][Width-1:0] push_data;
  logic [NumWritePorts-1:0][1:0] push_fifo_id;
  logic push_receiver_in_reset;
  logic [1:0] push_credit;
  logic push_full;
  logic [2:0] credit_available_push;
  logic [2:0] credit_count_push;
  logic [NumFifos-1:0] pop_valid;
  logic [NumFifos-1:0][Width-1:0] pop_data;
  logic [NumFifos-1:0] pop_empty;
  logic [NumReadPorts-1:0][NumFifos-1:0] arb_request;
  logic [NumReadPorts-1:0] arb_enable_priority_update;

  logic [NumWritePorts-1:0] data_ram_wr_valid;
  logic [NumWritePorts-1:0][AddrWidth-1:0] data_ram_wr_addr;
  logic [NumWritePorts-1:0][Width-1:0] data_ram_wr_data;
  logic [NumReadPorts-1:0] data_ram_rd_addr_valid;
  logic [NumReadPorts-1:0][AddrWidth-1:0] data_ram_rd_addr;
  logic [NumReadPorts-1:0] data_ram_rd_data_valid;
  logic [NumReadPorts-1:0][Width-1:0] data_ram_rd_data;

  logic [NumWritePorts-1:0] ptr_ram_wr_valid;
  logic [NumWritePorts-1:0][AddrWidth-1:0] ptr_ram_wr_addr;
  logic [NumWritePorts-1:0][AddrWidth-1:0] ptr_ram_wr_data;
  logic [NumReadPorts-1:0] ptr_ram_rd_addr_valid;
  logic [NumReadPorts-1:0][AddrWidth-1:0] ptr_ram_rd_addr;
  logic [NumReadPorts-1:0] ptr_ram_rd_data_valid;
  logic [NumReadPorts-1:0][AddrWidth-1:0] ptr_ram_rd_data;

  assign push_valid = {push_valid_1, push_valid_0};
  assign push_data = {push_data_1, push_data_0};
  assign push_fifo_id = {push_fifo_id_1, push_fifo_id_0};

  br_ram_flops #(
      .Depth(Depth),
      .Width(Width),
      .NumWritePorts(NumWritePorts),
      .NumReadPorts(NumReadPorts),
      .DepthTiles(1),
      .WidthTiles(1),
      .AddressDepthStages(0),
      .ReadDataDepthStages(0),
      .ReadDataWidthStages(0)
  ) br_ram_flops_data (
      .wr_clk(clk),
      .wr_rst(rst),
      .wr_valid(data_ram_wr_valid),
      .wr_addr(data_ram_wr_addr),
      .wr_data(data_ram_wr_data),
      .wr_word_en({NumWritePorts{1'b1}}),
      .rd_clk(clk),
      .rd_rst(rst),
      .rd_addr_valid(data_ram_rd_addr_valid),
      .rd_addr(data_ram_rd_addr),
      .rd_data_valid(data_ram_rd_data_valid),
      .rd_data(data_ram_rd_data)
  );

  br_ram_flops #(
      .Depth(Depth),
      .Width(AddrWidth),
      .NumWritePorts(NumWritePorts),
      .NumReadPorts(NumReadPorts),
      .DepthTiles(1),
      .WidthTiles(1),
      .AddressDepthStages(0),
      .ReadDataDepthStages(0),
      .ReadDataWidthStages(0)
  ) br_ram_flops_pointer (
      .wr_clk(clk),
      .wr_rst(rst),
      .wr_valid(ptr_ram_wr_valid),
      .wr_addr(ptr_ram_wr_addr),
      .wr_data(ptr_ram_wr_data),
      .wr_word_en({NumWritePorts{1'b1}}),
      .rd_clk(clk),
      .rd_rst(rst),
      .rd_addr_valid(ptr_ram_rd_addr_valid),
      .rd_addr(ptr_ram_rd_addr),
      .rd_data_valid(ptr_ram_rd_data_valid),
      .rd_data(ptr_ram_rd_data)
  );

  br_fifo_shared_dynamic_ctrl_push_credit_ext_arbiter #(
      .NumFifos(NumFifos),
      .Depth(Depth),
      .Width(Width),
      .NumWritePorts(NumWritePorts),
      .NumReadPorts(NumReadPorts),
      .StagingBufferDepth(StagingBufferDepth),
      .NumLinkedListsPerFifo(NumLinkedListsPerFifo),
      .RegisterPopOutputs(RegisterPopOutputs),
      .RegisterDeallocation(RegisterDeallocation),
      .DataRamReadLatency(0),
      .PointerRamReadLatency(0),
      .ArbiterAlwaysGrants(1),
      .RegisterPushOutputs(RegisterPushOutputs),
      .EnableCoverPushCreditStall(1),
      .EnableCoverCreditWithhold(1),
      .EnableCoverPushSenderInReset(1),
      .EnableAssertFinalNotValid(1)
  ) br_fifo_shared_dynamic_ctrl_push_credit_inst (.*);
endmodule : fifo_top
