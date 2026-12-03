// SPDX-License-Identifier: Apache-2.0

`define BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT fifo_top
`define BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_POP br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_pop_ctrl_ext_arbiter_inst
`define BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR br_fifo_shared_dynamic_ctrl_push_credit_inst.monitor

// Bitlevel-native end-to-end checker for the dynamic shared FIFO. Ownership
// ghosts reify the freelist partition; modular position stamps turn each
// implicit pointer chain into arithmetic FIFO order.
module fifo_convergence_checker #(
    parameter int NumFifos = 3,
    parameter int Depth = 5,
    parameter int Width = 8,
    parameter int NumWritePorts = 1,
    parameter int NumReadPorts = 2,
    parameter int NumLinkedListsPerFifo = 1,
    parameter int StagingBufferDepth = 1,
    parameter bit RegisterPopOutputs = 0,
    parameter bit RegisterDeallocation = 0,
    parameter int DataRamAddressDepthStages = 0,
    parameter int DataRamReadDataDepthStages = 0,
    parameter int DataRamReadDataWidthStages = 0,
    parameter int PointerRamAddressDepthStages = 0,
    parameter int PointerRamReadDataDepthStages = 0,
    parameter int PointerRamReadDataWidthStages = 0,
    parameter bit RegisterPushOutputs = 0,
    localparam int FifoIdWidth = br_math::clamped_clog2(NumFifos),
    localparam int AddrWidth = br_math::clamped_clog2(Depth),
    localparam int CountWidth = $clog2(Depth + 1),
    localparam int OwnerWidth = $clog2(NumFifos + 1),
    localparam int PositionWidth = $clog2(Depth) + 1,
    localparam int AllocCountWidth = $clog2(NumWritePorts + 1),
    localparam int PopCreditWidth =
        $clog2(br_math::min2(NumReadPorts, NumFifos) + 1)
) (
    input logic clk,
    input logic rst,
    input logic push_sender_in_reset,
    input logic push_receiver_in_reset,
    input logic push_credit_stall,
    input logic [$clog2(NumWritePorts+1)-1:0] push_credit,
    input logic [NumWritePorts-1:0] push_valid,
    input logic [NumWritePorts-1:0][Width-1:0] push_data,
    input logic [NumWritePorts-1:0][FifoIdWidth-1:0] push_fifo_id,
    input logic push_full,
    input logic [CountWidth-1:0] credit_initial_push,
    input logic [CountWidth-1:0] credit_withhold_push,
    input logic [CountWidth-1:0] credit_available_push,
    input logic [CountWidth-1:0] credit_count_push,
    input logic [NumFifos-1:0] pop_valid,
    input logic [NumFifos-1:0] pop_ready,
    input logic [NumFifos-1:0][Width-1:0] pop_data,
    input logic [NumFifos-1:0] pop_empty
);
  localparam logic [OwnerWidth-1:0] FreeOwner = OwnerWidth'(NumFifos);
  wire either_rst = rst || push_sender_in_reset;
  localparam int DataRamReadLatency =
      DataRamAddressDepthStages + DataRamReadDataDepthStages +
      DataRamReadDataWidthStages;
  localparam bit HasStagingBuffer = RegisterPopOutputs || (DataRamReadLatency > 0);
  localparam int PointerRamReadLatency =
      PointerRamAddressDepthStages + PointerRamReadDataDepthStages +
      PointerRamReadDataWidthStages;

  wire [NumWritePorts-1:0] push_fire =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.data_ram_wr_valid;
  wire [NumWritePorts-1:0][Width-1:0] actual_push_data =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.data_ram_wr_data;
  wire [NumWritePorts-1:0][FifoIdWidth-1:0] actual_push_fifo_id =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.internal_push_fifo_id;
  wire [NumFifos-1:0] pop_fire = pop_valid & pop_ready;
  wire [NumWritePorts-1:0][AddrWidth-1:0] alloc_slot =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.data_ram_wr_addr;
  wire [NumFifos-1:0][AddrWidth-1:0] head =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.head;
  wire [NumFifos-1:0] head_valid =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.head_valid;
  logic [NumFifos-1:0] head_ready;
  for (genvar q = 0; q < NumFifos; q++) begin : gen_head_ready_view
    assign head_ready[q] =
        `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.head_ready[q];
  end
  wire [NumFifos-1:0] read_issue = head_valid & head_ready;
  wire [NumFifos-1:0] dealloc_valid =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.dealloc_valid;
  wire [NumFifos-1:0][AddrWidth-1:0] dealloc_entry_id =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.dealloc_entry_id;
  wire [NumFifos-1:0][CountWidth-1:0] ram_items =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.ram_items;
  wire [NumFifos-1:0] ram_empty =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.ram_empty;
  logic [NumFifos-1:0][CountWidth-1:0] staged_items;
  logic [NumFifos-1:0] stage_inflight;
  logic [NumFifos-1:0] stage_buffer_valid;
  logic [NumFifos-1:0] stage_buffer_bypass;
  logic [NumFifos-1:0][Width-1:0] stage_buffer_data;
  logic [NumFifos-1:0] stage_return_valid;
  logic [NumFifos-1:0][Width-1:0] stage_return_data;
  for (genvar q = 0; q < NumFifos; q++) begin : gen_staged_items_view
    if (HasStagingBuffer) begin : gen_has_staging_buffer
      assign staged_items[q] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_POP.gen_fifo_ram_read[q].gen_staging_buffer.br_fifo_staging_buffer.staged_items;
    end else begin : gen_no_staging_buffer
      assign staged_items[q] = '0;
    end
    if ((DataRamReadLatency == 1) && !RegisterPopOutputs) begin : gen_latency1_stage
      assign stage_inflight[q] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_POP.gen_fifo_ram_read[q].gen_staging_buffer.br_fifo_staging_buffer.gen_single_entry_buffer.ram_rd_inflight_count;
      assign stage_buffer_valid[q] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_POP.gen_fifo_ram_read[q].gen_staging_buffer.br_fifo_staging_buffer.gen_single_entry_buffer.buffer_valid;
      assign stage_buffer_bypass[q] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_POP.gen_fifo_ram_read[q].gen_staging_buffer.br_fifo_staging_buffer.gen_single_entry_buffer.buffer_bypass;
      assign stage_buffer_data[q] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_POP.gen_fifo_ram_read[q].gen_staging_buffer.br_fifo_staging_buffer.gen_single_entry_buffer.buffer_data;
      assign stage_return_valid[q] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_POP.fifo_ram_rd_data_valid[q];
      assign stage_return_data[q] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_POP.fifo_ram_rd_data[q];
    end else begin : gen_no_latency1_stage
      assign stage_inflight[q] = 1'b0;
      assign stage_buffer_valid[q] = 1'b0;
      assign stage_buffer_bypass[q] = 1'b0;
      assign stage_buffer_data[q] = '0;
      assign stage_return_valid[q] = 1'b0;
      assign stage_return_data[q] = '0;
    end
  end

  wire [Depth-1:0] unstaged_free =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.unstaged_free_entries;
  wire [AllocCountWidth-1:0] alloc_sendable =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.alloc_sendable;
  wire [NumWritePorts-1:0] alloc_lowest_prio;
  if (NumWritePorts > 1) begin : gen_multi_port_alloc_priority
    assign alloc_lowest_prio =
        `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.lowest_prio;
  end else begin : gen_single_port_alloc_priority
    assign alloc_lowest_prio = '1;
  end
  wire [NumWritePorts-1:0][AddrWidth-1:0] staged_free_slot =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.alloc_entry_id;
  wire [PopCreditWidth-1:0] pop_credit =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.pop_credit;
  wire [$clog2(NumFifos+1)-1:0] dealloc_count_stage1 =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_delay_dealloc_count.stages[1];
  logic [CountWidth-1:0] dealloc_pipeline_credits;
  logic dealloc_pipeline_stages_ok;
  wire [CountWidth-1:0] registered_dealloc_credits =
      RegisterDeallocation ? CountWidth'($countones(dealloc_valid)) : '0;
  if (RegisterPushOutputs) begin : gen_one_dealloc_count_stage
    assign dealloc_pipeline_credits =
        registered_dealloc_credits + CountWidth'(dealloc_count_stage1);
    assign dealloc_pipeline_stages_ok =
        dealloc_count_stage1 <= NumReadPorts;
  end else begin : gen_two_dealloc_count_stages
    wire [$clog2(NumFifos+1)-1:0] dealloc_count_stage2 =
        `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_delay_dealloc_count.stages[2];
    assign dealloc_pipeline_credits =
        registered_dealloc_credits + CountWidth'(dealloc_count_stage1) +
        CountWidth'(dealloc_count_stage2);
    assign dealloc_pipeline_stages_ok =
        (dealloc_count_stage1 <= NumReadPorts) &&
        (dealloc_count_stage2 <= NumReadPorts);
  end

  logic [Depth-1:0] staged_free;
  always_comb begin
    staged_free = '0;
    for (int s = 0; s < Depth; s++) begin
      for (int p = 0; p < NumWritePorts; p++) begin
        staged_free[s] |= (alloc_sendable > p) &&
            (staged_free_slot[p] == AddrWidth'(s));
      end
    end
  end
  wire [Depth-1:0] free_mask = unstaged_free | staged_free;
  logic [Depth-1:0] dealloc_pending_mask;
  always_comb begin
    dealloc_pending_mask = '0;
    if (RegisterDeallocation) begin
      for (int s = 0; s < Depth; s++) begin
        for (int q = 0; q < NumFifos; q++) begin
          dealloc_pending_mask[s] |=
              dealloc_valid[q] && (dealloc_entry_id[q] == AddrWidth'(s));
        end
      end
    end
  end
  wire [Depth-1:0] logical_free_mask = free_mask | dealloc_pending_mask;

  logic [NumFifos-1:0][NumLinkedListsPerFifo-1:0][AddrWidth-1:0] ll_head_state;
  logic [NumFifos-1:0][NumLinkedListsPerFifo-1:0][AddrWidth-1:0] ll_tail_state;
  logic [NumFifos-1:0][NumLinkedListsPerFifo-1:0][CountWidth-1:0] ll_count_state;
  logic [NumFifos-1:0][NumLinkedListsPerFifo-1:0] ll_empty_state;
  logic [NumFifos-1:0][NumLinkedListsPerFifo-1:0] ll_head_valid_state;
  logic [NumFifos-1:0][NumLinkedListsPerFifo-1:0] ll_head_select;
  logic [NumFifos-1:0][NumLinkedListsPerFifo-1:0] ll_tail_select;
  logic [NumFifos-1:0] pointer_return_valid;
  logic [NumFifos-1:0][AddrWidth-1:0] pointer_return_data;
  for (genvar q = 0; q < NumFifos; q++) begin : gen_tail_view
    for (genvar l = 0; l < NumLinkedListsPerFifo; l++) begin : gen_list_view
      assign ll_head_state[q][l] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[q].br_tracker_linked_list_ctrl.ll_head[l];
      assign ll_tail_state[q][l] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[q].br_tracker_linked_list_ctrl.ll_tail[l];
      assign ll_count_state[q][l] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[q].br_tracker_linked_list_ctrl.ll_count[l];
      assign ll_empty_state[q][l] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[q].br_tracker_linked_list_ctrl.ll_empty[l];
      assign ll_head_valid_state[q][l] =
          `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[q].br_tracker_linked_list_ctrl.ll_head_valid[l];
    end
    assign ll_head_select[q] =
        `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[q].br_tracker_linked_list_ctrl.ll_head_select_read;
    assign ll_tail_select[q] =
        `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[q].br_tracker_linked_list_ctrl.ll_tail_select;
    assign pointer_return_valid[q] =
        `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[q].ctrl_ptr_ram_rd_data_valid;
    assign pointer_return_data[q] =
        `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[q].ctrl_ptr_ram_rd_data;
  end

  logic [NumFifos-1:0][CountWidth-1:0] selected_ll_count;
  always_comb begin
    selected_ll_count = '0;
    for (int q = 0; q < NumFifos; q++) begin
      for (int l = 0; l < NumLinkedListsPerFifo; l++) begin
        if (ll_head_select[q][l]) begin
          selected_ll_count[q] = ll_count_state[q][l];
        end
      end
    end
  end

  wire [CountWidth-1:0] sender_credits =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_credit.fv_credit_cnt;
  logic [CountWidth-1:0] credit_inflight, credit_inflight_next;
  always_comb begin
    credit_inflight_next = credit_inflight +
        CountWidth'($countones(read_issue)) - CountWidth'(pop_credit);
  end
  always_ff @(posedge clk) begin
    if (rst || push_sender_in_reset) begin
      credit_inflight <= '0;
    end else begin
      credit_inflight <= credit_inflight_next;
    end
  end

  // NOTE: environment assumptions (asm_*) and the six reset-output target
  // assertions (ast_MAIN_RST_*) are GIVEN specification and live in the bound
  // module fifo_env (harness/fifo_env.sv). This checker contains only the
  // strengthening lemmas (ast_LEM_*): the solution to the safety exercise.

  // Ownership and position ghost state. Deallocation is applied before
  // allocation, matching the freelist's same-cycle precedence.
  logic [Depth-1:0][OwnerWidth-1:0] ghost_owner, ghost_owner_next;
  logic [NumFifos-1:0][PositionWidth-1:0] issue_count, issue_count_next;
  logic [NumFifos-1:0][PositionWidth-1:0] retire_count, retire_count_next;
  logic [Depth-1:0][PositionWidth-1:0] position, position_next;

  always_comb begin
    ghost_owner_next = ghost_owner;
    issue_count_next = issue_count;
    retire_count_next = retire_count;
    position_next = position;
    for (int q = 0; q < NumFifos; q++) begin
      if (read_issue[q]) begin
        ghost_owner_next[head[q]] = FreeOwner;
        retire_count_next[q] = retire_count[q] + PositionWidth'(1);
      end
    end
    for (int p = 0; p < NumWritePorts; p++) begin
      if (push_fire[p]) begin
        ghost_owner_next[alloc_slot[p]] = OwnerWidth'(actual_push_fifo_id[p]);
        position_next[alloc_slot[p]] = issue_count_next[actual_push_fifo_id[p]];
        issue_count_next[actual_push_fifo_id[p]] =
            issue_count_next[actual_push_fifo_id[p]] + PositionWidth'(1);
      end
    end
  end

  always_ff @(posedge clk) begin
    if (either_rst) begin
      ghost_owner <= {Depth{FreeOwner}};
      issue_count <= '0;
      retire_count <= '0;
      position <= '0;
    end else begin
      ghost_owner <= ghost_owner_next;
      issue_count <= issue_count_next;
      retire_count <= retire_count_next;
      position <= position_next;
    end
  end

  // With one cycle of pointer-RAM latency, the list head is intentionally
  // stale/invalid for one state. Capture the successor at retirement and
  // bridge the registered RAM return to that expected repair value.
  wire [Depth-1:0][AddrWidth-1:0] next_ptr;
  logic [NumFifos-1:0] head_repair_pending, head_repair_pending_next;
  logic [NumFifos-1:0][AddrWidth-1:0] head_repair_slot, head_repair_slot_next;
  always_comb begin
    head_repair_pending_next = head_repair_pending;
    head_repair_slot_next = head_repair_slot;
    for (int q = 0; q < NumFifos; q++) begin
      if (pointer_return_valid[q]) begin
        head_repair_pending_next[q] = 1'b0;
      end
      if ((PointerRamReadLatency == 1) && read_issue[q] &&
          (selected_ll_count[q] > CountWidth'(1))) begin
        head_repair_pending_next[q] = 1'b1;
        head_repair_slot_next[q] = next_ptr[head[q]];
      end
    end
  end

  always_ff @(posedge clk) begin
    if (either_rst) begin
      head_repair_pending <= '0;
      head_repair_slot <= '0;
    end else begin
      head_repair_pending <= head_repair_pending_next;
      head_repair_slot <= head_repair_slot_next;
    end
  end

  wire [Depth-1:0] ghost_free;
  wire [Depth-1:0] owner_ok;
  wire [Depth-1:0] window_ok;
  wire [Depth-1:0] link_ok;
  for (genvar s = 0; s < Depth; s++) begin : gen_slot_lemmas
    wire [OwnerWidth-1:0] owner = ghost_owner[s];
    wire [PositionWidth-1:0] offset = position[s] - retire_count[owner];
    wire [PositionWidth-1:0] fill = issue_count[owner] - retire_count[owner];
    wire [PositionWidth-1:0] distance = issue_count[owner] - position[s];
    assign next_ptr[s] =
        `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_ram_flops_pointer.gen_row[0].gen_col[0].br_ram_flops_tile.mem[s];
    assign ghost_free[s] = owner == FreeOwner;
    assign owner_ok[s] = owner < NumFifos;
    assign window_ok[s] = ghost_free[s] ||
        (owner_ok[s] && (offset < fill));
    assign link_ok[s] = ghost_free[s] || !owner_ok[s] ||
        (distance <= PositionWidth'(NumLinkedListsPerFifo)) ||
        ((next_ptr[s] < Depth) &&
         (ghost_owner[next_ptr[s]] == owner) &&
         (position[next_ptr[s]] ==
          position[s] + PositionWidth'(NumLinkedListsPerFifo)));
  end

  wire [NumFifos-1:0] count_ok;
  wire [NumFifos-1:0] head_ok;
  wire [NumFifos-1:0] tail_ok;
  wire [NumFifos-1:0] queue_status_ok;
  wire [NumFifos-1:0] stage_state_ok;
  wire [NumFifos-1:0] head_pipeline_ok;
  wire [NumFifos-1:0][NumLinkedListsPerFifo-1:0] list_count_ok;
  wire [NumFifos-1:0][NumLinkedListsPerFifo-1:0] list_head_ok;
  wire [NumFifos-1:0][NumLinkedListsPerFifo-1:0] list_tail_ok;
  wire [NumFifos-1:0] list_select_ok;
  for (genvar q = 0; q < NumFifos; q++) begin : gen_queue_lemmas
    assign count_ok[q] =
        (issue_count[q] - retire_count[q]) == PositionWidth'(ram_items[q]);
    assign head_ok[q] = (ram_items[q] == 0) || !head_valid[q] ||
        ((head[q] < Depth) &&
         (ghost_owner[head[q]] == OwnerWidth'(q)) &&
         (position[head[q]] == retire_count[q]));
    assign tail_ok[q] = &list_tail_ok[q];
    assign queue_status_ok[q] =
        (ram_items[q] <= CountWidth'(Depth)) &&
        (staged_items[q] <= CountWidth'(StagingBufferDepth)) &&
        (ram_empty[q] == (ram_items[q] == 0)) &&
        (head_valid[q] == (!ram_empty[q] && !head_repair_pending[q])) &&
        (pop_empty[q] == ((ram_items[q] + staged_items[q]) == 0)) &&
        (!RegisterPopOutputs || (pop_valid[q] == (staged_items[q] != 0)));
    assign stage_state_ok[q] =
        ((DataRamReadLatency != 1) || RegisterPopOutputs) ||
        ((staged_items[q] == CountWidth'(stage_inflight[q]) +
                             CountWidth'(stage_buffer_valid[q])) &&
         !(stage_inflight[q] && stage_buffer_valid[q]) &&
         !stage_buffer_bypass[q] &&
         (stage_return_valid[q] == stage_inflight[q]) &&
         (pop_valid[q] == (stage_return_valid[q] || stage_buffer_valid[q])));
    assign head_pipeline_ok[q] =
        (PointerRamReadLatency == 0) ?
            !head_repair_pending[q] :
            ((head_repair_pending[q] == pointer_return_valid[q]) &&
             (!head_repair_pending[q] ||
              ((head_repair_slot[q] < Depth) &&
               (ghost_owner[head_repair_slot[q]] == OwnerWidth'(q)) &&
               (position[head_repair_slot[q]] == retire_count[q]) &&
               (pointer_return_data[q] == head_repair_slot[q]))));
    if (NumLinkedListsPerFifo == 1) begin : gen_one_list_lemmas
      assign list_select_ok[q] = (ll_head_select[q] == 1'b1) &&
          (ll_tail_select[q] == 1'b1);
      assign list_count_ok[q][0] =
          (ll_count_state[q][0] == ram_items[q]) &&
          (ll_empty_state[q][0] == (ll_count_state[q][0] == 0));
      assign list_head_ok[q][0] = (ll_count_state[q][0] == 0) ||
          !ll_head_valid_state[q][0] ||
          ((ll_head_state[q][0] < Depth) &&
           (ghost_owner[ll_head_state[q][0]] == OwnerWidth'(q)) &&
           (position[ll_head_state[q][0]] == retire_count[q]));
      assign list_tail_ok[q][0] = (ll_count_state[q][0] == 0) ||
          ((ll_tail_state[q][0] < Depth) &&
           (ghost_owner[ll_tail_state[q][0]] == OwnerWidth'(q)) &&
           (position[ll_tail_state[q][0]] ==
            issue_count[q] - PositionWidth'(1)));
    end else begin : gen_two_list_lemmas
      wire [NumLinkedListsPerFifo-1:0] expected_head_select =
          NumLinkedListsPerFifo'(1) << retire_count[q][0];
      wire [NumLinkedListsPerFifo-1:0] expected_tail_select =
          NumLinkedListsPerFifo'(1) << issue_count[q][0];
      assign list_select_ok[q] =
          (ll_head_select[q] == expected_head_select) &&
          (ll_tail_select[q] == expected_tail_select);
      for (genvar l = 0; l < NumLinkedListsPerFifo; l++) begin : gen_list_lemmas
        wire [CountWidth-1:0] expected_count =
            (ram_items[q] >> 1) +
            CountWidth'(ram_items[q][0] &&
                        (retire_count[q][0] == 1'(l)));
        wire [PositionWidth-1:0] expected_head_position =
            retire_count[q] +
            PositionWidth'(retire_count[q][0] != 1'(l));
        wire [PositionWidth-1:0] newest_position =
            issue_count[q] - PositionWidth'(1);
        wire [PositionWidth-1:0] expected_tail_position =
            newest_position -
            PositionWidth'(newest_position[0] != 1'(l));
        assign list_count_ok[q][l] =
            (ll_count_state[q][l] == expected_count) &&
            (ll_empty_state[q][l] == (expected_count == 0)) &&
            (ll_head_valid_state[q][l] == (expected_count != 0));
        assign list_head_ok[q][l] = (expected_count == 0) ||
            ((ll_head_state[q][l] < Depth) &&
             (ghost_owner[ll_head_state[q][l]] == OwnerWidth'(q)) &&
             (position[ll_head_state[q][l]] == expected_head_position));
        assign list_tail_ok[q][l] = (expected_count == 0) ||
            ((ll_tail_state[q][l] < Depth) &&
             (ghost_owner[ll_tail_state[q][l]] == OwnerWidth'(q)) &&
             (position[ll_tail_state[q][l]] == expected_tail_position));
      end
    end
  end

  logic [CountWidth:0] count_total;
  always_comb begin
    count_total = '0;
    for (int q = 0; q < NumFifos; q++) begin
      count_total += ram_items[q];
    end
  end
  wire conserve_ok = $countones(~ghost_free) == count_total;
  wire [CountWidth+2:0] credit_total =
      sender_credits + credit_count_push + count_total + credit_inflight +
      (RegisterPushOutputs ? CountWidth'(push_credit) : CountWidth'(0));
  logic push_path_ok;
  logic push_slots_in_range;
  logic staged_slots_in_range;
  logic staged_slots_unique;
  logic staged_slots_canonical;
  always_comb begin
    push_path_ok = push_fire == push_valid;
    push_slots_in_range = 1'b1;
    staged_slots_in_range = 1'b1;
    staged_slots_unique = 1'b1;
    staged_slots_canonical = (NumWritePorts == 1) ||
        (alloc_sendable <= NumWritePorts);
    for (int p = 0; p < NumWritePorts; p++) begin
      push_path_ok &= !push_fire[p] ||
          ((actual_push_fifo_id[p] == push_fifo_id[p]) &&
           (actual_push_data[p] == push_data[p]));
      push_slots_in_range &= !push_fire[p] || (alloc_slot[p] < Depth);
      staged_slots_in_range &=
          (alloc_sendable <= p) || (staged_free_slot[p] < Depth);
      staged_slots_canonical &=
          (NumWritePorts == 1) || (alloc_sendable > p) ||
          (staged_free_slot[p] == '0);
      for (int r = p + 1; r < NumWritePorts; r++) begin
        staged_slots_unique &= (alloc_sendable <= r) ||
            (staged_free_slot[p] != staged_free_slot[r]);
      end
    end
  end
  wire [CountWidth-1:0] monitor_credit_count;
  wire [CountWidth-1:0] monitor_max_credit;
  wire credit_state_ok =
      (monitor_max_credit <= CountWidth'(Depth)) &&
      (monitor_credit_count == sender_credits) &&
      (sender_credits <= CountWidth'(Depth)) &&
      (credit_inflight <= CountWidth'(Depth)) &&
      (credit_count_push <= CountWidth'(Depth)) &&
      (credit_available_push <= CountWidth'(Depth)) &&
      (push_credit <= NumWritePorts) &&
      dealloc_pipeline_stages_ok &&
      (credit_inflight == dealloc_pipeline_credits) &&
      (CountWidth'(pop_credit) <=
       credit_inflight + CountWidth'($countones(read_issue))) &&
      (credit_total == (CountWidth+3)'(monitor_max_credit));
  wire resource_ok = ($countones(read_issue) <= NumReadPorts) &&
      (HasStagingBuffer || (read_issue == pop_fire));

  // Reuse the existing monitor's arbitrary-datum scoreboard as the end-to-end
  // property.  The ownership/position ghost identifies its unique physical
  // slot while the datum is still resident in RAM.
  //
  // The monitor's scoreboard sizes its occupancy/remaining counters to
  // $clog2(MAX_PENDING + IN_CHUNKS + 1), where MAX_PENDING = Depth +
  // StagingBufferDepth and IN_CHUNKS = NumWritePorts, leaving representable
  // headroom above MAX_PENDING. Read them at that full width: a narrower read
  // silently drops the counters' high bits, so induction is free to park a
  // remaining/occupancy in that headroom (an unreachable state the range,
  // frame, and liveness lemmas below would then misread).
  localparam int ScoreboardMaxPending = Depth + StagingBufferDepth;
  localparam int ScoreboardCountWidth =
      $clog2(ScoreboardMaxPending + NumWritePorts + 1);
  wire [FifoIdWidth-1:0] scoreboard_fifo_id;
  wire [ScoreboardCountWidth-1:0] scoreboard_occupancy;
  wire [ScoreboardCountWidth-1:0] scoreboard_remaining;
  wire scoreboard_tracking;
  wire [Width-1:0] scoreboard_tracked_data;
  assign monitor_credit_count =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_credit.fv_credit_cnt;
  assign monitor_max_credit =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_credit.fv_max_credit;
  assign scoreboard_fifo_id =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_checker.fv_fifo_id;
  assign scoreboard_occupancy =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_checker.scoreboard.occupancy;
  assign scoreboard_remaining =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_checker.scoreboard.remaining;
  assign scoreboard_tracking =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_checker.scoreboard.tracking;
  assign scoreboard_tracked_data =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.`BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR.fv_checker.scoreboard.tracked_data;
  wire scoreboard_in_output = scoreboard_tracking &&
      (scoreboard_remaining == 0) &&
      (HasStagingBuffer ? pop_valid[scoreboard_fifo_id] :
                          pop_fire[scoreboard_fifo_id]);
  wire [PositionWidth-1:0] scoreboard_ram_position =
      retire_count[scoreboard_fifo_id] + PositionWidth'(
          scoreboard_remaining - CountWidth'(
              HasStagingBuffer && pop_valid[scoreboard_fifo_id]));
  wire [Depth-1:0] scoreboard_slot_match;
  wire [Depth-1:0] scoreboard_data_match;
  for (genvar s = 0; s < Depth; s++) begin : gen_scoreboard_slot
    wire [Width-1:0] physical_data =
        `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_ram_flops_data.gen_row[0].gen_col[0].br_ram_flops_tile.mem[s][0];
    assign scoreboard_slot_match[s] =
        !scoreboard_in_output && scoreboard_tracking &&
        (ghost_owner[s] == OwnerWidth'(scoreboard_fifo_id)) &&
        (position[s] == scoreboard_ram_position);
    assign scoreboard_data_match[s] =
        scoreboard_slot_match[s] &&
        (physical_data == scoreboard_tracked_data);
  end
  logic dealloc_pending_ids_ok;
  always_comb begin
    dealloc_pending_ids_ok = 1'b1;
    if (RegisterDeallocation) begin
      for (int q = 0; q < NumFifos; q++) begin
        dealloc_pending_ids_ok &=
            !dealloc_valid[q] || (dealloc_entry_id[q] < Depth);
      end
    end
  end

  // The freelist output register is itself part of the physical free set.
  ast_LEM_FREELIST: assert property (
      @(posedge clk) disable iff (rst)
      staged_slots_in_range && staged_slots_unique &&
      staged_slots_canonical &&
      $onehot(alloc_lowest_prio) &&
      ((unstaged_free & staged_free) == '0) &&
      dealloc_pending_ids_ok &&
      ($countones(dealloc_pending_mask) <= NumReadPorts) &&
      ((free_mask & dealloc_pending_mask) == '0)
  );
  ast_LEM_FRAME: assert property (
      @(posedge clk) disable iff (rst) ghost_free == logical_free_mask
  );
  ast_LEM_OWNER: assert property (
      @(posedge clk) disable iff (rst) &(ghost_free | owner_ok)
  );
  ast_LEM_COUNT: assert property (
      @(posedge clk) disable iff (rst) &count_ok
  );
  ast_LEM_RESOURCE: assert property (
      @(posedge clk) disable iff (rst)
      resource_ok &&
      push_slots_in_range
  );
  ast_LEM_STATUS: assert property (
      @(posedge clk) disable iff (rst)
      (&queue_status_ok) &&
      (push_full == !alloc_sendable)
  );
  ast_LEM_CREDIT: assert property (
      @(posedge clk) disable iff (either_rst) credit_state_ok && push_path_ok
  );
  ast_LEM_STAGE_STATE: assert property (
      @(posedge clk) disable iff (rst) &stage_state_ok
  );
  ast_LEM_HEAD_PIPELINE: assert property (
      @(posedge clk) disable iff (rst) &head_pipeline_ok
  );

  // These facts are a single structural SCC. Whole-set --prove supplies all
  // siblings at T while checking every fact at T+1.
  ast_LEM_WINDOW: assert property (
      @(posedge clk) disable iff (rst) &window_ok
  );
  ast_LEM_HEAD: assert property (
      @(posedge clk) disable iff (rst) (&head_ok) && (&list_head_ok)
  );
  ast_LEM_TAIL: assert property (
      @(posedge clk) disable iff (rst) &tail_ok
  );
  ast_LEM_LISTS: assert property (
      @(posedge clk) disable iff (rst) (&list_count_ok) && (&list_select_ok)
  );
  ast_LEM_LINK: assert property (
      @(posedge clk) disable iff (rst) &link_ok
  );
  ast_LEM_CONSERVE: assert property (
      @(posedge clk) disable iff (rst) conserve_ok
  );
  ast_LEM_SCOREBOARD_COUNT: assert property (
      @(posedge clk) disable iff (either_rst)
      scoreboard_occupancy ==
          (ram_items[scoreboard_fifo_id] +
           CountWidth'(staged_items[scoreboard_fifo_id]))
  );
  ast_LEM_SCOREBOARD_LIVE: assert property (
      @(posedge clk) disable iff (either_rst)
      scoreboard_tracking |->
          (scoreboard_remaining < scoreboard_occupancy)
  );
  ast_LEM_SCOREBOARD_FRAME: assert property (
      @(posedge clk) disable iff (either_rst)
      scoreboard_tracking |->
          (scoreboard_in_output ?
               (pop_data[scoreboard_fifo_id] == scoreboard_tracked_data) :
               ($onehot(scoreboard_slot_match) && |scoreboard_data_match))
  );
  ast_LEM_SENDER_RESET_MODELS: assert property (
      @(posedge clk) disable iff (rst)
      push_sender_in_reset |->
          (scoreboard_occupancy == '0) &&
          (scoreboard_remaining == '0) &&
          !scoreboard_tracking &&
          (monitor_credit_count == '0)
  );
  // The existing monitor protocol makes sender reset an initial-reset
  // extension (it cannot reassert after deassertion).  Consequently the
  // registered credit output has already been cleared while the extension is
  // active; this is the reachability strengthening of the RTL's one-cycle
  // push_sender_in_reset_no_push_credit_a behavior.
  ast_LEM_SENDER_RESET_CREDIT: assert property (
      @(posedge clk) disable iff (rst)
      push_sender_in_reset |-> !push_credit
  );

  // Correspondences with the RTL's own state. All state is observed through XMRs; no
  // DUT RTL instrumentation is needed.
  wire [Depth-1:0] rtl_allocated_entries =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.allocated_entries;
  wire [Depth-1:0] rtl_staged_entries =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.staged_entries;
  wire [CountWidth-1:0] receiver_occupancy =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.occupancy;
  wire [$clog2(NumFifos+1)-1:0] dealloc_count_next =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.dealloc_count_next;
  wire [$clog2(NumFifos+1)-1:0] dealloc_count_stage2 =
      `BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT.br_fifo_shared_dynamic_ctrl_push_credit_inst.br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_delay_dealloc_count.stages[2];

  ast_LEM_INTEGRATION_PARTITION: assert property (
      @(posedge clk) disable iff (either_rst)
      (rtl_allocated_entries == ~logical_free_mask) &&
      (rtl_staged_entries == staged_free)
  );
  ast_LEM_RECEIVER_OCCUPANCY: assert property (
      @(posedge clk) disable iff (rst)
      {1'b0, receiver_occupancy} == (count_total + credit_inflight)
  );
  ast_LEM_DEALLOC_DELAY_PIPE: assert property (
      @(posedge clk) disable iff (either_rst)
      (dealloc_count_stage1 == $past(dealloc_count_next)) &&
      (dealloc_count_stage2 == $past(dealloc_count_stage1))
  );
  ast_LEM_DEALLOC_TO_FREE: assert property (
      @(posedge clk) disable iff (either_rst)
      (|dealloc_valid) |=> (|unstaged_free)
  );
  ast_LEM_FREE_TO_ALLOC: assert property (
      @(posedge clk) disable iff (either_rst)
      (!$past(either_rst) && (|unstaged_free)) |=> (alloc_sendable != '0)
  );

`ifdef FIFO_LIVENESS
  // The liveness layer (fifo_liveness_layer.sv): ranking
  // lemmas, a tracked-drain target and -helpful guards, reading this scaffold
  // by name.  The safety configuration neither defines the macro nor lists it.
  fifo_liveness_layer #(
      .NumFifos(NumFifos),
      .NumWritePorts(NumWritePorts),
      .NumReadPorts(NumReadPorts),
      .CountWidth(CountWidth),
      .AddrWidth(AddrWidth),
      .FifoIdWidth(FifoIdWidth),
      .ScoreboardCountWidth(ScoreboardCountWidth)
  ) liveness (.*);
`endif

endmodule : fifo_convergence_checker

bind fifo_top fifo_convergence_checker #(
    .NumFifos(NumFifos),
    .Depth(Depth),
    .Width(Width),
    .NumWritePorts(NumWritePorts),
    .NumReadPorts(NumReadPorts),
    .NumLinkedListsPerFifo(NumLinkedListsPerFifo),
    .StagingBufferDepth(StagingBufferDepth),
    .RegisterPopOutputs(RegisterPopOutputs),
    .RegisterDeallocation(RegisterDeallocation),
    .RegisterPushOutputs(RegisterPushOutputs),
    .DataRamAddressDepthStages(DataRamAddressDepthStages),
    .DataRamReadDataDepthStages(DataRamReadDataDepthStages),
    .DataRamReadDataWidthStages(DataRamReadDataWidthStages),
    .PointerRamAddressDepthStages(PointerRamAddressDepthStages),
    .PointerRamReadDataDepthStages(PointerRamReadDataDepthStages),
    .PointerRamReadDataWidthStages(PointerRamReadDataWidthStages)
) fifo_checker (.*);

`undef BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_MONITOR
`undef BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_POP
`undef BR_FIFO_SHARED_DYNAMIC_PUSH_CREDIT_ROOT
