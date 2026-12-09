# Safety properties

The 382 safety assertions the exercise asserts, grouped by the file that
declares them. Each assertion links to its line, shows what it checks, and
lists its instances: a block's checks repeat for every copy of the block in
the design.

- **Upstream FPV monitors** (`bedrock-rtl/`): end-to-end checks upstream
  binds onto the FIFO.
- **Harness** (`harness/`): the scoreboard's two checks and our six
  reset-output checks.
- **Upstream RTL** (`bedrock-rtl/`): checks each bedrock-rtl block makes
  about itself. *Integration* checks are about the block's inputs;
  *implementation* checks are about its own correctness.

Expressions are shown without their clocking: every assertion is sampled on
`posedge clk` and disabled during reset. Instance paths are below the FIFO
instance, `fifo_top.br_fifo_shared_dynamic_ctrl_push_credit_inst`, except
the harness's `fifo_env_inst`, which is bound to `fifo_top`.

The two liveness targets are in [liveness.md](liveness.md).

## By file

| File | Source | Assertions |
|---|---|---|
| [`ext_arb_fv_monitor.sv`](#ext_arb_fv_monitorsv) | Upstream FPV monitor | 6 |
| [`br_fifo_fv_ram.sv`](#br_fifo_fv_ramsv) | Upstream FPV monitor | 4 |
| [`br_credit_receiver_fpv_monitor.sv`](#br_credit_receiver_fpv_monitorsv) | Upstream FPV monitor | 1 |
| [`fifo_env.sv`](#fifo_envsv) | Harness | 6 |
| [`fv_scoreboard.sv`](#fv_scoreboardsv) | Harness | 2 |
| [`br_counter.sv`](#br_countersv) | Upstream RTL | 60 |
| [`br_flow_checks_valid_data_intg.sv`](#br_flow_checks_valid_data_intgsv) | Upstream RTL | 43 |
| [`br_flow_checks_valid_data_impl.sv`](#br_flow_checks_valid_data_implsv) | Upstream RTL | 36 |
| [`br_tracker_linked_list_ctrl.sv`](#br_tracker_linked_list_ctrlsv) | Upstream RTL | 36 |
| [`br_enc_priority_encoder.sv`](#br_enc_priority_encodersv) | Upstream RTL | 29 |
| [`br_flow_arb_core.sv`](#br_flow_arb_coresv) | Upstream RTL | 18 |
| [`br_tracker_freelist.sv`](#br_tracker_freelistsv) | Upstream RTL | 18 |
| [`br_credit_counter.sv`](#br_credit_countersv) | Upstream RTL | 14 |
| [`br_delay_valid.sv`](#br_delay_validsv) | Upstream RTL | 14 |
| [`br_fifo_shared_pop_ctrl_ext_arbiter.sv`](#br_fifo_shared_pop_ctrl_ext_arbitersv) | Upstream RTL | 12 |
| [`br_arb_multi_rr.sv`](#br_arb_multi_rrsv) | Upstream RTL | 9 |
| [`br_delay_shift_reg.sv`](#br_delay_shift_regsv) | Upstream RTL | 9 |
| [`br_multi_xfer_distributor_core.sv`](#br_multi_xfer_distributor_coresv) | Upstream RTL | 8 |
| [`br_credit_receiver.sv`](#br_credit_receiversv) | Upstream RTL | 6 |
| [`br_enc_bin2onehot.sv`](#br_enc_bin2onehotsv) | Upstream RTL | 6 |
| [`br_flow_demux_select_unstable.sv`](#br_flow_demux_select_unstablesv) | Upstream RTL | 6 |
| [`br_flow_fork_select_multihot.sv`](#br_flow_fork_select_multihotsv) | Upstream RTL | 6 |
| [`br_flow_mux_core.sv`](#br_flow_mux_coresv) | Upstream RTL | 6 |
| [`br_multi_xfer_checks_sendable_data_intg.sv`](#br_multi_xfer_checks_sendable_data_intgsv) | Upstream RTL | 5 |
| [`br_enc_onehot2bin.sv`](#br_enc_onehot2binsv) | Upstream RTL | 4 |
| [`br_enc_priority_dynamic.sv`](#br_enc_priority_dynamicsv) | Upstream RTL | 4 |
| [`br_multi_xfer_checks_sendable_data_impl.sv`](#br_multi_xfer_checks_sendable_data_implsv) | Upstream RTL | 4 |
| [`br_fifo_shared_dynamic_ptr_mgr.sv`](#br_fifo_shared_dynamic_ptr_mgrsv) | Upstream RTL | 3 |
| [`br_fifo_shared_dynamic_push_ctrl_credit.sv`](#br_fifo_shared_dynamic_push_ctrl_creditsv) | Upstream RTL | 3 |
| [`br_delay.sv`](#br_delaysv) | Upstream RTL | 1 |
| [`br_delay_nr.sv`](#br_delay_nrsv) | Upstream RTL | 1 |
| [`br_fifo_shared_dynamic_push_ctrl.sv`](#br_fifo_shared_dynamic_push_ctrlsv) | Upstream RTL | 1 |
| [`br_fifo_shared_read_xbar.sv`](#br_fifo_shared_read_xbarsv) | Upstream RTL | 1 |
| **Total** | Upstream FPV monitor 11, Harness 8, Upstream RTL 363 | **382** |

## ext_arb_fv_monitor.sv

[`bedrock-rtl/rtl/ext_arb_fv_monitor.sv`](../bedrock-rtl/rtl/ext_arb_fv_monitor.sv) · Upstream FPV monitor · 6 assertions

- [`arb_req_hold_until_grant_a`](../bedrock-rtl/rtl/ext_arb_fv_monitor.sv#L30): `(arb_request[r][f] && (!arb_grant[r][f])) |=> arb_request[r][f]`
  - `monitor.fv_arb.gen_arb[0].gen_arb_request[0].arb_req_hold_until_grant_a`
  - `monitor.fv_arb.gen_arb[0].gen_arb_request[1].arb_req_hold_until_grant_a`
  - `monitor.fv_arb.gen_arb[0].gen_arb_request[2].arb_req_hold_until_grant_a`
  - `monitor.fv_arb.gen_arb[1].gen_arb_request[0].arb_req_hold_until_grant_a`
  - `monitor.fv_arb.gen_arb[1].gen_arb_request[1].arb_req_hold_until_grant_a`
  - `monitor.fv_arb.gen_arb[1].gen_arb_request[2].arb_req_hold_until_grant_a`

## br_fifo_fv_ram.sv

[`bedrock-rtl/rtl/br_fifo_fv_ram.sv`](../bedrock-rtl/rtl/br_fifo_fv_ram.sv) · Upstream FPV monitor · 4 assertions

- [`no_write_conflict_a`](../bedrock-rtl/rtl/br_fifo_fv_ram.sv#L59): `(ram_wr_valid[porta] && ram_wr_valid[portb]) |-> (ram_wr_addr[porta] != ram_wr_addr[portb])`
  - `monitor.fv_data_ram.gen_write_conflict_checks.gen_write_conflict_a[0].gen_write_conflict_b[1].no_write_conflict_a`
  - `monitor.fv_ptr_ram.gen_write_conflict_checks.gen_write_conflict_a[0].gen_write_conflict_b[1].no_write_conflict_a`
- [`wr_conflict_a`](../bedrock-rtl/rtl/br_fifo_fv_ram.sv#L83): `!((ram_wr_valid[a] && ram_wr_valid[b]) && (ram_wr_addr[a] == ram_wr_addr[b]))`
  - `monitor.fv_data_ram.gen_wr_conflict_a[0].gen_wr_conflict_b[1].wr_conflict_a`
  - `monitor.fv_ptr_ram.gen_wr_conflict_a[0].gen_wr_conflict_b[1].wr_conflict_a`

## br_credit_receiver_fpv_monitor.sv

[`bedrock-rtl/rtl/br_credit_receiver_fpv_monitor.sv`](../bedrock-rtl/rtl/br_credit_receiver_fpv_monitor.sv) · Upstream FPV monitor · 1 assertion

- [`fv_credit_sanity_a`](../bedrock-rtl/rtl/br_credit_receiver_fpv_monitor.sv#L85): `fv_credit_cnt <= fv_max_credit`
  - `monitor.fv_credit.fv_credit_sanity_a`

## fifo_env.sv

[`harness/fifo_env.sv`](../harness/fifo_env.sv) · Harness · 6 assertions

- [`ast_MAIN_RST_PUSH_CREDIT`](../harness/fifo_env.sv#L65): `either_rst |=> (push_credit == '0)`
  - `fifo_env_inst.ast_MAIN_RST_PUSH_CREDIT`
- [`ast_MAIN_RST_POP_VALID`](../harness/fifo_env.sv#L68): `either_rst |=> (pop_valid == '0)`
  - `fifo_env_inst.ast_MAIN_RST_POP_VALID`
- [`ast_MAIN_RST_DATA_RAM_WR_VALID`](../harness/fifo_env.sv#L71): `either_rst |=> (data_ram_wr_valid == '0)`
  - `fifo_env_inst.ast_MAIN_RST_DATA_RAM_WR_VALID`
- [`ast_MAIN_RST_DATA_RAM_RD_ADDR_VALID`](../harness/fifo_env.sv#L74): `either_rst |=> (data_ram_rd_addr_valid == '0)`
  - `fifo_env_inst.ast_MAIN_RST_DATA_RAM_RD_ADDR_VALID`
- [`ast_MAIN_RST_PTR_RAM_WR_VALID`](../harness/fifo_env.sv#L77): `either_rst |=> (ptr_ram_wr_valid == '0)`
  - `fifo_env_inst.ast_MAIN_RST_PTR_RAM_WR_VALID`
- [`ast_MAIN_RST_PTR_RAM_RD_ADDR_VALID`](../harness/fifo_env.sv#L80): `either_rst |=> (ptr_ram_rd_addr_valid == '0)`
  - `fifo_env_inst.ast_MAIN_RST_PTR_RAM_RD_ADDR_VALID`

## fv_scoreboard.sv

[`harness/fv_scoreboard.sv`](../harness/fv_scoreboard.sv) · Harness · 2 assertions

- [`data_order_a`](../harness/fv_scoreboard.sv#L284): `(immediate_delivery || tracked_delivery) |-> (effective_outgoing_data[(CHUNK_WIDTH - 1):0] == (immediate_delivery ? selected_incoming_data : tracked_data))`
  - `monitor.fv_checker.scoreboard.u_scoreboard.gen_in_order.data_order_a`
- [`occupancy_range_a`](../harness/fv_scoreboard.sv#L291): `occupancy <= MAX_PENDING`
  - `monitor.fv_checker.scoreboard.u_scoreboard.gen_in_order.occupancy_range_a`

## br_counter.sv

[`bedrock-rtl/rtl/br_counter.sv`](../bedrock-rtl/rtl/br_counter.sv) · Upstream RTL · 60 assertions

- [`incr_in_range_a`](../bedrock-rtl/rtl/br_counter.sv#L120) *(integration)*: `incr_valid |-> (incr <= MaxIncrement)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.incr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.incr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.incr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.incr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.incr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.incr_in_range_a`
- [`decr_in_range_a`](../bedrock-rtl/rtl/br_counter.sv#L121) *(integration)*: `decr_valid |-> (decr <= MaxDecrement)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.decr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.decr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.decr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.decr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.decr_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.decr_in_range_a`
- [`initial_value_in_range_a`](../bedrock-rtl/rtl/br_counter.sv#L122) *(integration)*: `initial_value <= MaxValue`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.initial_value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.initial_value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.initial_value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.initial_value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.initial_value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.initial_value_in_range_a`
- [`no_wrap_or_saturate_a`](../bedrock-rtl/rtl/br_counter.sv#L142) *(integration)*: `value_extended_next <= MaxValue`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_no_wrap_or_saturate_assert.no_wrap_or_saturate_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_no_wrap_or_saturate_assert.no_wrap_or_saturate_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_no_wrap_or_saturate_assert.no_wrap_or_saturate_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_no_wrap_or_saturate_assert.no_wrap_or_saturate_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_no_wrap_or_saturate_assert.no_wrap_or_saturate_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_no_wrap_or_saturate_assert.no_wrap_or_saturate_a`
- [`value_in_range_a`](../bedrock-rtl/rtl/br_counter.sv#L256) *(implementation)*: `value <= MaxValue`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.value_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.value_in_range_a`
- [`value_next_in_range_a`](../bedrock-rtl/rtl/br_counter.sv#L257) *(implementation)*: `value_next <= MaxValue`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.value_next_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.value_next_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.value_next_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.value_next_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.value_next_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.value_next_in_range_a`
- [`value_next_propagates_a`](../bedrock-rtl/rtl/br_counter.sv#L258) *(implementation)*: `##(1) (!$past(rst)) |-> (value == $past(value_next))`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.value_next_propagates_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.value_next_propagates_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.value_next_propagates_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.value_next_propagates_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.value_next_propagates_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.value_next_propagates_a`
- [`no_zero_increment_a`](../bedrock-rtl/rtl/br_counter.sv#L267) *(implementation)*: `incr_valid |-> (incr > '0)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_assert_no_zero_change.no_zero_increment_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_assert_no_zero_change.no_zero_increment_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_assert_no_zero_change.no_zero_increment_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_assert_no_zero_change.no_zero_increment_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_assert_no_zero_change.no_zero_increment_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_assert_no_zero_change.no_zero_increment_a`
- [`no_zero_decrement_a`](../bedrock-rtl/rtl/br_counter.sv#L268) *(implementation)*: `decr_valid |-> (decr > '0)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_assert_no_zero_change.no_zero_decrement_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_assert_no_zero_change.no_zero_decrement_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_assert_no_zero_change.no_zero_decrement_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_assert_no_zero_change.no_zero_decrement_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_assert_no_zero_change.no_zero_decrement_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_assert_no_zero_change.no_zero_decrement_a`
- [`no_reinit_a`](../bedrock-rtl/rtl/br_counter.sv#L286) *(implementation)*: `!reinit`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_assert_no_reinit.no_reinit_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_assert_no_reinit.no_reinit_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_assert_no_reinit.no_reinit_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_assert_no_reinit.no_reinit_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].br_counter_ll_count.gen_assert_no_reinit.no_reinit_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].br_counter_ll_count.gen_assert_no_reinit.no_reinit_a`

## br_flow_checks_valid_data_intg.sv

[`bedrock-rtl/rtl/br_flow_checks_valid_data_intg.sv`](../bedrock-rtl/rtl/br_flow_checks_valid_data_intg.sv) · Upstream RTL · 43 assertions

- [`valid_data_stable_when_backpressured_a`](../bedrock-rtl/rtl/br_flow_checks_valid_data_intg.sv#L69) *(integration)*: `((!ready[i]) && valid[i]) |=> (valid[i] && $stable(data[i]))`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[0].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[1].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[2].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[1].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[2].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[1].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[2].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[1].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[2].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[1].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[2].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_flow_checks_valid_data_intg_head.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_flow_checks_valid_data_intg_head.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[1].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_flow_checks_valid_data_intg_head.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[2].valid_data_stable_when_backpressured_a`
- [`no_backpressure_a`](../bedrock-rtl/rtl/br_flow_checks_valid_data_intg.sv#L84) *(integration)*: `valid[i] |-> ready[i]`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_flow_checks_valid_data_intg_inst.gen_no_backpressure_checks.gen_no_backpressure_per_flow[0].no_backpressure_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_flow_checks_valid_data_intg_inst.gen_no_backpressure_checks.gen_no_backpressure_per_flow[1].no_backpressure_a`
- [`data_known_a`](../bedrock-rtl/rtl/br_flow_checks_valid_data_intg.sv#L90) *(integration)*: `valid[i] |-> (!$isunknown(data[i]))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_flow_checks_valid_data_intg_inst.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_flow_checks_valid_data_intg_inst.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[0].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[1].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[2].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[2].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[2].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[2].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[2].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_flow_checks_valid_data_intg_head.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_flow_checks_valid_data_intg_head.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_flow_checks_valid_data_intg_head.gen_data_known_checks.gen_data_known_per_flow[2].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[0].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[1].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[2].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.br_flow_checks_valid_data_intg.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`

## br_flow_checks_valid_data_impl.sv

[`bedrock-rtl/rtl/br_flow_checks_valid_data_impl.sv`](../bedrock-rtl/rtl/br_flow_checks_valid_data_impl.sv) · Upstream RTL · 36 assertions

- [`valid_data_stable_when_backpressured_a`](../bedrock-rtl/rtl/br_flow_checks_valid_data_impl.sv#L75) *(implementation)*: `((!ready[i]) && valid[i]) |=> (valid[i] && $stable(data[i]))`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.br_flow_checks_valid_data_impl_head.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.br_flow_checks_valid_data_impl_head.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.br_flow_checks_valid_data_impl_head.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[0].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[0].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[1].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[1].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[1].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[1].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[2].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[0].valid_data_stable_when_backpressured_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[2].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_backpressure_checks.gen_valid_stability_checks.gen_valid_data_stability_checks.gen_valid_data_stability_per_flow[1].valid_data_stable_when_backpressured_a`
- [`no_backpressure_a`](../bedrock-rtl/rtl/br_flow_checks_valid_data_impl.sv#L92) *(implementation)*: `valid[i] |-> ready[i]`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.br_flow_checks_valid_data_impl_pop.gen_no_backpressure_checks.gen_no_backpressure_per_flow[0].no_backpressure_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.br_flow_checks_valid_data_impl_pop.gen_no_backpressure_checks.gen_no_backpressure_per_flow[1].no_backpressure_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_impl.gen_no_backpressure_checks.gen_no_backpressure_per_flow[0].no_backpressure_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_checks_valid_data_impl.gen_no_backpressure_checks.gen_no_backpressure_per_flow[0].no_backpressure_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_impl.gen_no_backpressure_checks.gen_no_backpressure_per_flow[0].no_backpressure_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_checks_valid_data_impl.gen_no_backpressure_checks.gen_no_backpressure_per_flow[0].no_backpressure_a`
- [`data_known_a`](../bedrock-rtl/rtl/br_flow_checks_valid_data_impl.sv#L98) *(implementation)*: `valid[i] |-> (!$isunknown(data[i]))`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.br_flow_checks_valid_data_impl_head.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.br_flow_checks_valid_data_impl_head.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.br_flow_checks_valid_data_impl_head.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.br_flow_checks_valid_data_impl_pop.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.br_flow_checks_valid_data_impl_pop.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[0].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[0].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[1].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[1].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[2].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[2].br_flow_demux_select_unstable_inst.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[0].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[0].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[1].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[1].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[2].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[0].data_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[2].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.br_flow_checks_valid_data_impl.gen_data_known_checks.gen_data_known_per_flow[1].data_known_a`

## br_tracker_linked_list_ctrl.sv

[`bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv`](../bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv) · Upstream RTL · 36 assertions

- [`next_tail_in_range_a`](../bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv#L73) *(integration)*: `next_tail_valid[i] |-> (next_tail[i] < Depth)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_next_tail_checks[0].next_tail_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_next_tail_checks[1].next_tail_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_next_tail_checks[0].next_tail_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_next_tail_checks[1].next_tail_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_next_tail_checks[0].next_tail_in_range_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_next_tail_checks[1].next_tail_in_range_a`
- [`no_reuse_popped_head_a`](../bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv#L74) *(integration)*: `(next_tail_valid[i] && head_valid) |-> (next_tail[i] != head)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_next_tail_checks[0].no_reuse_popped_head_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_next_tail_checks[1].no_reuse_popped_head_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_next_tail_checks[0].no_reuse_popped_head_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_next_tail_checks[1].no_reuse_popped_head_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_next_tail_checks[0].no_reuse_popped_head_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_next_tail_checks[1].no_reuse_popped_head_a`
- [`ptr_ram_rd_zero_latency_a`](../bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv#L79) *(integration)*: `ptr_ram_rd_addr_valid == ptr_ram_rd_data_valid`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_zero_read_latency_check.ptr_ram_rd_zero_latency_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_zero_read_latency_check.ptr_ram_rd_zero_latency_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_zero_read_latency_check.ptr_ram_rd_zero_latency_a`
- [`ptr_ram_rd_latency_match_a`](../bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv#L177) *(implementation)*: `ptr_ram_rd_data_valid == ll_head_select_write_valid`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.ptr_ram_rd_latency_match_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.ptr_ram_rd_latency_match_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.ptr_ram_rd_latency_match_a`
- [`no_head_update_conflict_a`](../bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv#L440): `!(ll_head_update_from_next_tail && ll_head_update_from_ptr_ram)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[0].no_head_update_conflict_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_linked_list[1].no_head_update_conflict_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[0].no_head_update_conflict_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_linked_list[1].no_head_update_conflict_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[0].no_head_update_conflict_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_linked_list[1].no_head_update_conflict_a`
- [`ll_ptr_ram_wr_valid_onehot_a`](../bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv#L490) *(implementation)*: `$onehot0(ll_ptr_ram_wr_valid[i])`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_ptr_ram_write[0].gen_multi_ll_ptr_ram_write.ll_ptr_ram_wr_valid_onehot_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_ptr_ram_write[1].gen_multi_ll_ptr_ram_write.ll_ptr_ram_wr_valid_onehot_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_ptr_ram_write[0].gen_multi_ll_ptr_ram_write.ll_ptr_ram_wr_valid_onehot_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_ptr_ram_write[1].gen_multi_ll_ptr_ram_write.ll_ptr_ram_wr_valid_onehot_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_ptr_ram_write[0].gen_multi_ll_ptr_ram_write.ll_ptr_ram_wr_valid_onehot_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_ptr_ram_write[1].gen_multi_ll_ptr_ram_write.ll_ptr_ram_wr_valid_onehot_a`
- [`items_zero_on_empty_a`](../bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv#L508) *(implementation)*: `empty == (items == 0)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.items_zero_on_empty_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.items_zero_on_empty_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.items_zero_on_empty_a`
- [`no_head_valid_when_empty_a`](../bedrock-rtl/rtl/br_tracker_linked_list_ctrl.sv#L509) *(implementation)*: `empty |-> (!head_valid)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.no_head_valid_when_empty_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.no_head_valid_when_empty_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.no_head_valid_when_empty_a`

## br_enc_priority_encoder.sv

[`bedrock-rtl/rtl/br_enc_priority_encoder.sv`](../bedrock-rtl/rtl/br_enc_priority_encoder.sv) · Upstream RTL · 29 assertions

- [`max_in_hot_a`](../bedrock-rtl/rtl/br_enc_priority_encoder.sv#L57) *(integration)*: `num_in_hot <= MaxInHot`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_check_max_in_hot.max_in_hot_a`
- [`in_masked_lsb_zero_a`](../bedrock-rtl/rtl/br_enc_priority_encoder.sv#L107) *(implementation)*: `in_masked[(out_idx - 1):0] == '0`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_internal[1].gen_out_masked_lsb_tieoff.in_masked_lsb_zero_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_internal[1].gen_out_masked_lsb_tieoff.in_masked_lsb_zero_a`
- [`out_onehot0_a`](../bedrock-rtl/rtl/br_enc_priority_encoder.sv#L157) *(implementation)*: `$onehot0(out[out_idx])`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[0].out_onehot0_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[1].out_onehot0_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_impl_checks[0].out_onehot0_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_impl_checks[1].out_onehot0_a`
- [`out_lowest_max_priority_a`](../bedrock-rtl/rtl/br_enc_priority_encoder.sv#L160) *(implementation)*: `(in_internal[out_idx] && (!prev_out[out_idx][out_idx])) |-> out_internal[out_idx][out_idx]`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[0].out_lowest_max_priority_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[1].out_lowest_max_priority_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_impl_checks[0].out_lowest_max_priority_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_impl_checks[1].out_lowest_max_priority_a`
- [`no_out_if_higher_prio_in_a`](../bedrock-rtl/rtl/br_enc_priority_encoder.sv#L168) *(implementation)*: `out_internal[out_idx][in_idx] |-> ((in_internal[(in_idx - 1):0] & (~prev_out[out_idx][(in_idx - 1):0])) == '0)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[0].gen_msb_input_impl_checks[1].no_out_if_higher_prio_in_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[0].gen_msb_input_impl_checks[2].no_out_if_higher_prio_in_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[0].gen_msb_input_impl_checks[3].no_out_if_higher_prio_in_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[0].gen_msb_input_impl_checks[4].no_out_if_higher_prio_in_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[1].gen_msb_input_impl_checks[2].no_out_if_higher_prio_in_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[1].gen_msb_input_impl_checks[3].no_out_if_higher_prio_in_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[1].gen_msb_input_impl_checks[4].no_out_if_higher_prio_in_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_impl_checks[0].gen_msb_input_impl_checks[1].no_out_if_higher_prio_in_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_impl_checks[0].gen_msb_input_impl_checks[2].no_out_if_higher_prio_in_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_impl_checks[1].gen_msb_input_impl_checks[2].no_out_if_higher_prio_in_a`
- [`no_out_without_prev_out_a`](../bedrock-rtl/rtl/br_enc_priority_encoder.sv#L177) *(implementation)*: `(|out_internal[out_idx]) |-> (num_prev_out[out_idx] == out_idx)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[1].gen_secondary_out_impl_checks.no_out_without_prev_out_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_impl_checks[1].gen_secondary_out_impl_checks.no_out_without_prev_out_a`
- [`out_lower_prio_than_prev_out_a`](../bedrock-rtl/rtl/br_enc_priority_encoder.sv#L185) *(implementation)*: `out_internal[out_idx][in_idx] |-> (prev_out[out_idx][(NumRequesters - 1):(in_idx + 1)] == '0)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[1].gen_secondary_out_impl_checks.gen_secondary_out_per_input_impl_checks[1].out_lower_prio_than_prev_out_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[1].gen_secondary_out_impl_checks.gen_secondary_out_per_input_impl_checks[2].out_lower_prio_than_prev_out_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_out_impl_checks[1].gen_secondary_out_impl_checks.gen_secondary_out_per_input_impl_checks[3].out_lower_prio_than_prev_out_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_out_impl_checks[1].gen_secondary_out_impl_checks.gen_secondary_out_per_input_impl_checks[1].out_lower_prio_than_prev_out_a`
- [`no_out_collision_a`](../bedrock-rtl/rtl/br_enc_priority_encoder.sv#L202) *(implementation)*: `out_intersect == '0`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_enc_priority_encoder_free_entries.gen_no_collision_check.no_out_collision_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.br_enc_priority_encoder_inst.gen_no_collision_check.no_out_collision_a`

## br_flow_arb_core.sv

[`bedrock-rtl/rtl/br_flow_arb_core.sv`](../bedrock-rtl/rtl/br_flow_arb_core.sv) · Upstream RTL · 18 assertions

- [`request_implies_grant_a`](../bedrock-rtl/rtl/br_flow_arb_core.sv#L84) *(implementation)*: `(|request) |-> (|grant)`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.gen_arbiter_always_grants_asserts.request_implies_grant_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.gen_arbiter_always_grants_asserts.request_implies_grant_a`
- [`grant_is_request_and_can_grant_a`](../bedrock-rtl/rtl/br_flow_arb_core.sv#L85) *(implementation)*: `grant == (request & can_grant)`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.gen_arbiter_always_grants_asserts.grant_is_request_and_can_grant_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.gen_arbiter_always_grants_asserts.grant_is_request_and_can_grant_a`
- [`grant_onehot0_a`](../bedrock-rtl/rtl/br_flow_arb_core.sv#L87) *(implementation)*: `$onehot0(grant)`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.grant_onehot0_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.grant_onehot0_a`
- [`push_handshake_onehot0_a`](../bedrock-rtl/rtl/br_flow_arb_core.sv#L132) *(implementation)*: `$onehot0((push_valid & push_ready))`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.push_handshake_onehot0_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.push_handshake_onehot0_a`
- [`no_push_ready_without_pop_ready_a`](../bedrock-rtl/rtl/br_flow_arb_core.sv#L133) *(implementation)*: `(|push_ready) |-> pop_ready`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.no_push_ready_without_pop_ready_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.no_push_ready_without_pop_ready_a`
- [`push_handshake_implies_pop_handshake_a`](../bedrock-rtl/rtl/br_flow_arb_core.sv#L134) *(implementation)*: `(|(push_valid & push_ready)) |-> (pop_valid_unstable & pop_ready)`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.push_handshake_implies_pop_handshake_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.push_handshake_implies_pop_handshake_a`
- [`only_accept_on_grant_a`](../bedrock-rtl/rtl/br_flow_arb_core.sv#L137) *(implementation)*: `(push_valid[i] & push_ready[i]) |-> grant[i]`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.gen_per_flow_impl_checks[0].only_accept_on_grant_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.gen_per_flow_impl_checks[1].only_accept_on_grant_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.br_flow_arb_core.gen_per_flow_impl_checks[2].only_accept_on_grant_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.gen_per_flow_impl_checks[0].only_accept_on_grant_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.gen_per_flow_impl_checks[1].only_accept_on_grant_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.br_flow_arb_core.gen_per_flow_impl_checks[2].only_accept_on_grant_a`

## br_tracker_freelist.sv

[`bedrock-rtl/rtl/br_tracker_freelist.sv`](../bedrock-rtl/rtl/br_tracker_freelist.sv) · Upstream RTL · 18 assertions

- [`dealloc_in_range_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L138) *(integration)*: `dealloc_valid[i] |-> (dealloc_entry_id[i] < NumEntries)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_intg_asserts[0].dealloc_in_range_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_intg_asserts[1].dealloc_in_range_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_intg_asserts[2].dealloc_in_range_a`
- [`no_dealloc_unallocated_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L139) *(integration)*: `dealloc_valid[i] |-> allocated_entries[dealloc_entry_id[i]]`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_intg_asserts[0].no_dealloc_unallocated_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_intg_asserts[1].no_dealloc_unallocated_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_intg_asserts[2].no_dealloc_unallocated_a`
- [`unique_dealloc_entry_id_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L143) *(integration)*: `(dealloc_valid[i] && dealloc_valid[j]) |-> (dealloc_entry_id[i] != dealloc_entry_id[j])`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_intg_asserts[0].gen_unique_dealloc_enabled.gen_unique_dealloc_intg_asserts[1].unique_dealloc_entry_id_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_intg_asserts[0].gen_unique_dealloc_enabled.gen_unique_dealloc_intg_asserts[2].unique_dealloc_entry_id_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_intg_asserts[1].gen_unique_dealloc_enabled.gen_unique_dealloc_intg_asserts[2].unique_dealloc_entry_id_a`
- [`staged_entries_le_num_ports_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L385) *(implementation)*: `$countones(staged_entries) <= NumAllocPerCycle`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.staged_entries_le_num_ports_a`
- [`no_lost_entries_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L389) *(implementation)*: `&all_entries`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.no_lost_entries_a`
- [`alloc_in_range_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L392) *(implementation)*: `(alloc_sendable > i) |-> (alloc_entry_id[i] < NumEntries)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_per_port_checks[0].alloc_in_range_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_per_port_checks[1].alloc_in_range_a`
- [`no_double_alloc_seq_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L405) *(implementation)*: `(alloc_sendable > i) |-> (!allocated_entries[alloc_entry_id[i]])`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_per_port_checks[0].gen_positive_latency_dealloc_check.no_double_alloc_seq_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_per_port_checks[1].gen_positive_latency_dealloc_check.no_double_alloc_seq_a`
- [`no_double_alloc_comb_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L412) *(implementation)*: `(alloc_sendable > j) |-> (alloc_entry_id[i] != alloc_entry_id[j])`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_per_port_checks[0].gen_no_double_alloc_comb_assert[1].no_double_alloc_comb_a`
- [`dealloc_count_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L418) *(implementation)*: `(|dealloc_valid) |-> ##(DeallocCountDelay) (dealloc_count == $past($countones(dealloc_valid),DeallocCountDelay))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_count_delay_check.dealloc_count_a`
- [`cut_through_latency_a`](../bedrock-rtl/rtl/br_tracker_freelist.sv#L428) *(implementation)*: `(|dealloc_valid) |-> ##(CutThroughLatency) (alloc_sendable != '0)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_nonzero_cut_through_latency_check.cut_through_latency_a`

## br_credit_counter.sv

[`bedrock-rtl/rtl/br_credit_counter.sv`](../bedrock-rtl/rtl/br_credit_counter.sv) · Upstream RTL · 14 assertions

- [`incr_in_range_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L136) *(integration)*: `incr_valid |-> (incr <= MaxIncrement)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.incr_in_range_a`
- [`decr_in_range_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L137) *(integration)*: `decr_valid |-> (decr <= MaxDecrement)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.decr_in_range_a`
- [`no_overflow_or_underflow_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L177) *(integration)*: `value_extended_next <= MaxValue`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.no_overflow_or_underflow_a`
- [`initial_value_in_range_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L185) *(integration)*: `$fell(rst) |-> ($past(initial_value) <= MaxValue)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.initial_value_in_range_a`
- [`withhold_in_range_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L188) *(integration)*: `withhold <= MaxValue`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.withhold_in_range_a`
- [`decr_lte_available_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L204) *(integration)*: `decr_valid |-> (decr <= available)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.gen_assert_decr_lte_available.decr_lte_available_a`
- [`reset_behavior_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L249) *(implementation)*: `$fell(rst) |-> (value == $past(initial_value))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.reset_behavior_a`
- [`value_next_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L252) *(implementation)*: `value_next == value_extended_next[(ValueWidth - 1):0]`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.value_next_a`
- [`value_updates_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L253) *(implementation)*: `##(1) (!$fell(rst)) |-> (value == $past(value_next))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.value_updates_a`
- [`nonzero_incr_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L260) *(implementation)*: `incr_valid |-> (incr != '0)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.gen_assert_nonzero_increment.nonzero_incr_a`
- [`incr_and_no_decr_c`](../bedrock-rtl/rtl/br_credit_counter.sv#L269) *(implementation)*: `(incr_valid && (!decr_valid)) |-> (value_next >= value)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.gen_assert_incr_and_no_decr.incr_and_no_decr_c`
- [`no_incr_and_decr_c`](../bedrock-rtl/rtl/br_credit_counter.sv#L271) *(implementation)*: `((!incr_valid) && decr_valid) |-> (value_next <= value)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.no_incr_and_decr_c`
- [`idle_noop_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L275) *(implementation)*: `((!incr_valid) && (!decr_valid)) |-> (value == value_next)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.gen_assert_idle_noop.idle_noop_a`
- [`active_noop_a`](../bedrock-rtl/rtl/br_credit_counter.sv#L277) *(implementation)*: `(((incr_valid && decr_valid) && decr_ready) && (incr == decr)) |-> (value == value_next)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.br_credit_counter.active_noop_a`

## br_delay_valid.sv

[`bedrock-rtl/rtl/br_delay_valid.sv`](../bedrock-rtl/rtl/br_delay_valid.sv) · Upstream RTL · 14 assertions

- [`valid_passthru_a`](../bedrock-rtl/rtl/br_delay_valid.sv#L91) *(implementation)*: `out_valid === in_valid`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_valid_ll_head_select.gen_zero_delay.valid_passthru_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_valid_ll_head_select.gen_zero_delay.valid_passthru_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_valid_ll_head_select.gen_zero_delay.valid_passthru_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_read_mux[0].br_delay_valid_fifo_ptr_ram_rd_data_valid.gen_zero_delay.valid_passthru_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_read_mux[1].br_delay_valid_fifo_ptr_ram_rd_data_valid.gen_zero_delay.valid_passthru_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_delay_valid_fifo_id.gen_zero_delay.valid_passthru_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_delay_valid_fifo_id.gen_zero_delay.valid_passthru_a`
- [`data_passthru_a`](../bedrock-rtl/rtl/br_delay_valid.sv#L92) *(implementation)*: `in_valid |-> (out === in)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_valid_ll_head_select.gen_zero_delay.data_passthru_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_valid_ll_head_select.gen_zero_delay.data_passthru_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_valid_ll_head_select.gen_zero_delay.data_passthru_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_read_mux[0].br_delay_valid_fifo_ptr_ram_rd_data_valid.gen_zero_delay.data_passthru_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_read_mux[1].br_delay_valid_fifo_ptr_ram_rd_data_valid.gen_zero_delay.data_passthru_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_delay_valid_fifo_id.gen_zero_delay.data_passthru_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_delay_valid_fifo_id.gen_zero_delay.data_passthru_a`

## br_fifo_shared_pop_ctrl_ext_arbiter.sv

[`bedrock-rtl/rtl/br_fifo_shared_pop_ctrl_ext_arbiter.sv`](../bedrock-rtl/rtl/br_fifo_shared_pop_ctrl_ext_arbiter.sv) · Upstream RTL · 12 assertions

- [`no_head_valid_on_empty_a`](../bedrock-rtl/rtl/br_fifo_shared_pop_ctrl_ext_arbiter.sv#L111) *(integration)*: `ram_empty[i] |-> (!head_valid[i])`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_per_fifo_intg_checks[0].no_head_valid_on_empty_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_per_fifo_intg_checks[1].no_head_valid_on_empty_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_per_fifo_intg_checks[2].no_head_valid_on_empty_a`
- [`pop_ready_stable_a`](../bedrock-rtl/rtl/br_fifo_shared_pop_ctrl_ext_arbiter.sv#L120) *(integration)*: `(pop_ready[i] && (!pop_valid[i])) |=> pop_ready[i]`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_no_staging_buffer_checks.gen_pop_ready_stable[0].pop_ready_stable_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_no_staging_buffer_checks.gen_pop_ready_stable[1].pop_ready_stable_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_no_staging_buffer_checks.gen_pop_ready_stable[2].pop_ready_stable_a`
- [`no_bypass_valid_a`](../bedrock-rtl/rtl/br_fifo_shared_pop_ctrl_ext_arbiter.sv#L177) *(implementation)*: `!bypass_valid_unstable[i]`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[0].gen_no_buffer.gen_no_buffer_no_bypass.no_bypass_valid_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[1].gen_no_buffer.gen_no_buffer_no_bypass.no_bypass_valid_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[2].gen_no_buffer.gen_no_buffer_no_bypass.no_bypass_valid_a`
- [`zero_read_latency_a`](../bedrock-rtl/rtl/br_fifo_shared_pop_ctrl_ext_arbiter.sv#L182) *(implementation)*: `(no_bypass_pop_valid && no_bypass_pop_ready) |-> fifo_ram_rd_data_valid[i]`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[0].gen_no_buffer.zero_read_latency_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[1].gen_no_buffer.zero_read_latency_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[2].gen_no_buffer.zero_read_latency_a`

## br_arb_multi_rr.sv

[`bedrock-rtl/rtl/br_arb_multi_rr.sv`](../bedrock-rtl/rtl/br_arb_multi_rr.sv) · Upstream RTL · 9 assertions

- [`grant_allowed_in_range_a`](../bedrock-rtl/rtl/br_arb_multi_rr.sv#L58) *(integration)*: `grant_allowed <= MaxGrantPerCycle`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.grant_allowed_in_range_a`
- [`no_more_request_than_allowed_a`](../bedrock-rtl/rtl/br_arb_multi_rr.sv#L62) *(integration)*: `$countones(request) <= grant_allowed`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.gen_more_request_than_allowed_assert.no_more_request_than_allowed_a`
- [`priority_update_always_enabled_a`](../bedrock-rtl/rtl/br_arb_multi_rr.sv#L68) *(integration)*: `(|request) |-> enable_priority_update`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.gen_priority_update_always_enabled_assert.priority_update_always_enabled_a`
- [`at_most_grant_allowed_granted_a`](../bedrock-rtl/rtl/br_arb_multi_rr.sv#L156) *(implementation)*: `$countones((request & grant)) <= grant_allowed`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.at_most_grant_allowed_granted_a`
- [`grant_count_correct_a`](../bedrock-rtl/rtl/br_arb_multi_rr.sv#L157) *(implementation)*: `$countones(grant) == grant_count`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.grant_count_correct_a`
- [`grant_ordered_onehot_a`](../bedrock-rtl/rtl/br_arb_multi_rr.sv#L160) *(implementation)*: `$onehot0(grant_ordered[i])`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.gen_grant_ordered_check[0].grant_ordered_onehot_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.gen_grant_ordered_check[1].grant_ordered_onehot_a`
- [`grant_ordered_subset_of_grant_a`](../bedrock-rtl/rtl/br_arb_multi_rr.sv#L161) *(implementation)*: `(grant_ordered[i] & grant) == grant_ordered[i]`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.gen_grant_ordered_check[0].grant_ordered_subset_of_grant_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.gen_grant_ordered_check[1].grant_ordered_subset_of_grant_a`

## br_delay_shift_reg.sv

[`bedrock-rtl/rtl/br_delay_shift_reg.sv`](../bedrock-rtl/rtl/br_delay_shift_reg.sv) · Upstream RTL · 9 assertions

- [`no_reinit_a`](../bedrock-rtl/rtl/br_delay_shift_reg.sv#L67) *(implementation)*: `!reinit`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_shift_reg_head.gen_assert_no_reinit.no_reinit_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_shift_reg_head.gen_assert_no_reinit.no_reinit_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_shift_reg_head.gen_assert_no_reinit.no_reinit_a`
- [`value_stable_a`](../bedrock-rtl/rtl/br_delay_shift_reg.sv#L69) *(implementation)*: `((!shift_en) && (!reinit)) |=> $stable(value)`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_shift_reg_head.value_stable_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_shift_reg_head.value_stable_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_shift_reg_head.value_stable_a`
- [`value_shifted_without_reinit_a`](../bedrock-rtl/rtl/br_delay_shift_reg.sv#L79) *(implementation)*: `(shift_en && (!reinit)) |=> (value == $past({stages[(NumStages - 2):0],shift_in}))`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[0].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_shift_reg_head.gen_assert_multi_stage.value_shifted_without_reinit_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[1].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_shift_reg_head.gen_assert_multi_stage.value_shifted_without_reinit_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_ll_ctrl[2].br_tracker_linked_list_ctrl.gen_ll_head_tail_select_shift_reg.br_delay_shift_reg_head.gen_assert_multi_stage.value_shifted_without_reinit_a`

## br_multi_xfer_distributor_core.sv

[`bedrock-rtl/rtl/br_multi_xfer_distributor_core.sv`](../bedrock-rtl/rtl/br_multi_xfer_distributor_core.sv) · Upstream RTL · 8 assertions

- [`no_more_pop_ready_than_sendable_a`](../bedrock-rtl/rtl/br_multi_xfer_distributor_core.sv#L81) *(integration)*: `$countones(pop_ready) <= push_sendable`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.gen_no_more_pop_ready_than_sendable_assert.no_more_pop_ready_than_sendable_a`
- [`grant_count_lt_allowed_a`](../bedrock-rtl/rtl/br_multi_xfer_distributor_core.sv#L85) *(implementation)*: `grant_count <= grant_allowed`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.grant_count_lt_allowed_a`
- [`grant_ordered_transposed_onehot_a`](../bedrock-rtl/rtl/br_multi_xfer_distributor_core.sv#L88) *(implementation)*: `$onehot0(grant_ordered_transposed[i])`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.gen_grant_ordered_transposed_checks[0].grant_ordered_transposed_onehot_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.gen_grant_ordered_transposed_checks[1].grant_ordered_transposed_onehot_a`
- [`grant_matches_grant_ordered_a`](../bedrock-rtl/rtl/br_multi_xfer_distributor_core.sv#L114) *(implementation)*: `grant == expected_grant_from_ordered`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.grant_matches_grant_ordered_a`
- [`grant_count_matches_grant_a`](../bedrock-rtl/rtl/br_multi_xfer_distributor_core.sv#L115) *(implementation)*: `grant_count == expected_count_from_grant`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.grant_count_matches_grant_a`
- [`pop_valid_at_most_sendable_a`](../bedrock-rtl/rtl/br_multi_xfer_distributor_core.sv#L142) *(implementation)*: `$countones(pop_valid) <= push_sendable`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.pop_valid_at_most_sendable_a`
- [`push_receivable_at_most_ready_a`](../bedrock-rtl/rtl/br_multi_xfer_distributor_core.sv#L143) *(implementation)*: `push_receivable <= $countones(pop_ready)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.push_receivable_at_most_ready_a`

## br_credit_receiver.sv

[`bedrock-rtl/rtl/br_credit_receiver.sv`](../bedrock-rtl/rtl/br_credit_receiver.sv) · Upstream RTL · 6 assertions

- [`no_push_overflow_a`](../bedrock-rtl/rtl/br_credit_receiver.sv#L153) *(integration)*: `(|push_valid) |-> (occupancy_next <= MaxCredit)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.no_push_overflow_a`
- [`pop_credit_in_range_a`](../bedrock-rtl/rtl/br_credit_receiver.sv#L154) *(integration)*: `pop_credit <= PopCreditMaxChange`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.pop_credit_in_range_a`
- [`push_credit_stall_a`](../bedrock-rtl/rtl/br_credit_receiver.sv#L256) *(implementation)*: `push_credit_stall |-> (!push_credit_internal)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.gen_push_credit_stall_impl_checks.push_credit_stall_a`
- [`over_withhold_a`](../bedrock-rtl/rtl/br_credit_receiver.sv#L272) *(implementation)*: `(credit_withhold > (credit_count + pop_credit)) |-> (!push_credit_internal)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.gen_credit_withhold_impl_checks.over_withhold_a`
- [`withhold_and_release_a`](../bedrock-rtl/rtl/br_credit_receiver.sv#L274) *(implementation)*: `((credit_count == credit_withhold) && push_credit_internal) |-> pop_credit`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.gen_credit_withhold_impl_checks.withhold_and_release_a`
- [`push_credit_in_range_a`](../bedrock-rtl/rtl/br_credit_receiver.sv#L278) *(implementation)*: `push_credit <= PushCreditMaxChange`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_credit_receiver.push_credit_in_range_a`

## br_enc_bin2onehot.sv

[`bedrock-rtl/rtl/br_enc_bin2onehot.sv`](../bedrock-rtl/rtl/br_enc_bin2onehot.sv) · Upstream RTL · 6 assertions

- [`in_within_range_a`](../bedrock-rtl/rtl/br_enc_bin2onehot.sv#L59) *(integration)*: `in_valid |-> (in < NumValues)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_entry_id_onehot[0].br_enc_bin2onehot_dealloc_entry_id.gen_in_range_check.in_within_range_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_entry_id_onehot[1].br_enc_bin2onehot_dealloc_entry_id.gen_in_range_check.in_within_range_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_entry_id_onehot[2].br_enc_bin2onehot_dealloc_entry_id.gen_in_range_check.in_within_range_a`
- [`out_onehot_a`](../bedrock-rtl/rtl/br_enc_bin2onehot.sv#L79) *(implementation)*: `in_valid |-> $onehot(out)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_entry_id_onehot[0].br_enc_bin2onehot_dealloc_entry_id.gen_out_onehot.out_onehot_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_entry_id_onehot[1].br_enc_bin2onehot_dealloc_entry_id.gen_out_onehot.out_onehot_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_dealloc_entry_id_onehot[2].br_enc_bin2onehot_dealloc_entry_id.gen_out_onehot.out_onehot_a`

## br_flow_demux_select_unstable.sv

[`bedrock-rtl/rtl/br_flow_demux_select_unstable.sv`](../bedrock-rtl/rtl/br_flow_demux_select_unstable.sv) · Upstream RTL · 6 assertions

- [`select_stable_a`](../bedrock-rtl/rtl/br_flow_demux_select_unstable.sv#L110) *(integration)*: `((!push_ready) && push_valid) |=> (push_valid && $stable(select))`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[0].br_flow_demux_select_unstable_inst.gen_select_checks.gen_select_stability_check.select_stable_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[1].br_flow_demux_select_unstable_inst.gen_select_checks.gen_select_stability_check.select_stable_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[2].br_flow_demux_select_unstable_inst.gen_select_checks.gen_select_stability_check.select_stable_a`
- [`select_known_and_in_range_a`](../bedrock-rtl/rtl/br_flow_demux_select_unstable.sv#L118) *(integration)*: `push_valid |-> ((!$isunknown(select)) && (select < NumFlows))`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[0].br_flow_demux_select_unstable_inst.select_known_and_in_range_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[1].br_flow_demux_select_unstable_inst.select_known_and_in_range_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_demux_rd_addr.gen_fifo_demux[2].br_flow_demux_select_unstable_inst.select_known_and_in_range_a`

## br_flow_fork_select_multihot.sv

[`bedrock-rtl/rtl/br_flow_fork_select_multihot.sv`](../bedrock-rtl/rtl/br_flow_fork_select_multihot.sv) · Upstream RTL · 6 assertions

- [`select_not_0_when_valid_a`](../bedrock-rtl/rtl/br_flow_fork_select_multihot.sv#L63) *(integration)*: `push_valid |-> (|push_select_multihot)`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[0].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.select_not_0_when_valid_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[1].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.select_not_0_when_valid_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[2].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.select_not_0_when_valid_a`
- [`select_multihot_known_a`](../bedrock-rtl/rtl/br_flow_fork_select_multihot.sv#L85) *(integration)*: `push_valid |-> (!$isunknown(push_select_multihot))`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[0].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.select_multihot_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[1].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.select_multihot_known_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.gen_fifo_ram_read[2].gen_no_buffer.br_flow_fork_head.br_flow_fork_select_multihot.select_multihot_known_a`

## br_flow_mux_core.sv

[`bedrock-rtl/rtl/br_flow_mux_core.sv`](../bedrock-rtl/rtl/br_flow_mux_core.sv) · Upstream RTL · 6 assertions

- [`data_selected_when_granted_a`](../bedrock-rtl/rtl/br_flow_mux_core.sv#L161) *(implementation)*: `(push_valid[i] && push_ready[i]) |-> (pop_data_unstable == push_data[i])`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.gen_data_selected_assert[0].data_selected_when_granted_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.gen_data_selected_assert[1].data_selected_when_granted_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[0].br_flow_mux_core_inst.gen_data_selected_assert[2].data_selected_when_granted_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.gen_data_selected_assert[0].data_selected_when_granted_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.gen_data_selected_assert[1].data_selected_when_granted_a`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.gen_read_port_mux[1].br_flow_mux_core_inst.gen_data_selected_assert[2].data_selected_when_granted_a`

## br_multi_xfer_checks_sendable_data_intg.sv

[`bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_intg.sv`](../bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_intg.sv) · Upstream RTL · 5 assertions

- [`sendable_no_revocation_a`](../bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_intg.sv#L40) *(integration)*: `(sendable > receivable) |=> (sendable >= $past((sendable - receivable)))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_multi_alloc_ports.gen_reg_alloc.br_multi_xfer_reg_fwd.br_multi_xfer_checks_sendable_data_intg_push.gen_backpressure_checks.sendable_no_revocation_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.br_multi_xfer_checks_sendable_data_intg_push.gen_backpressure_checks.sendable_no_revocation_a`
- [`data_known_a`](../bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_intg.sv#L69) *(integration)*: `(sendable > i) |-> (!$isunknown(data[i]))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.br_multi_xfer_checks_sendable_data_intg_push.gen_backpressure_checks.gen_data_stability_checks.gen_data_known_checks[0].data_known_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.br_multi_xfer_checks_sendable_data_intg_push.gen_backpressure_checks.gen_data_stability_checks.gen_data_known_checks[1].data_known_a`
- [`data_shifted_a`](../bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_intg.sv#L71) *(integration)*: `(sendable > receivable) |=> (data_masked == $past(data_shifted))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_multi_xfer_distributor_core_inst.br_multi_xfer_checks_sendable_data_intg_push.gen_backpressure_checks.gen_data_stability_checks.data_shifted_a`

## br_enc_onehot2bin.sv

[`bedrock-rtl/rtl/br_enc_onehot2bin.sv`](../bedrock-rtl/rtl/br_enc_onehot2bin.sv) · Upstream RTL · 4 assertions

- [`in_onehot_a`](../bedrock-rtl/rtl/br_enc_onehot2bin.sv#L64) *(integration)*: `$onehot0(in)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_push_entry_id[0].br_enc_onehot2bin_push_entry_id.in_onehot_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_push_entry_id[1].br_enc_onehot2bin_push_entry_id.in_onehot_a`
- [`out_within_range_a`](../bedrock-rtl/rtl/br_enc_onehot2bin.sv#L87) *(implementation)*: `out < NumValues`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_push_entry_id[0].br_enc_onehot2bin_push_entry_id.out_within_range_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_push_entry_id[1].br_enc_onehot2bin_push_entry_id.out_within_range_a`

## br_enc_priority_dynamic.sv

[`bedrock-rtl/rtl/br_enc_priority_dynamic.sv`](../bedrock-rtl/rtl/br_enc_priority_dynamic.sv) · Upstream RTL · 4 assertions

- [`lowest_prio_onehot_a`](../bedrock-rtl/rtl/br_enc_priority_dynamic.sv#L39) *(integration)*: `$onehot(lowest_prio)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.lowest_prio_onehot_a`
- [`in_high_prio_lsb_zero_a`](../bedrock-rtl/rtl/br_enc_priority_dynamic.sv#L83) *(implementation)*: `!in_high_prio[0]`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.in_high_prio_lsb_zero_a`
- [`out_onehot0_a`](../bedrock-rtl/rtl/br_enc_priority_dynamic.sv#L97) *(implementation)*: `$onehot0(out[i])`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.gen_out_checks[0].out_onehot0_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.gen_alloc_mapping.br_multi_xfer_distributor_rr_inst.br_arb_multi_rr_inst.u_enc_priority_dynamic.gen_out_checks[1].out_onehot0_a`

## br_multi_xfer_checks_sendable_data_impl.sv

[`bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_impl.sv`](../bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_impl.sv) · Upstream RTL · 4 assertions

- [`sendable_no_revocation_a`](../bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_impl.sv#L40) *(implementation)*: `(sendable > receivable) |=> (sendable >= $past((sendable - receivable)))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_multi_alloc_ports.gen_reg_alloc.br_multi_xfer_reg_fwd.br_multi_xfer_checks_sendable_data_impl_pop.gen_backpressure_checks.sendable_no_revocation_a`
- [`data_known_a`](../bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_impl.sv#L69) *(implementation)*: `(sendable > i) |-> (!$isunknown(data[i]))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_multi_alloc_ports.gen_reg_alloc.br_multi_xfer_reg_fwd.br_multi_xfer_checks_sendable_data_impl_pop.gen_backpressure_checks.gen_data_stability_checks.gen_data_known_checks[0].data_known_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_multi_alloc_ports.gen_reg_alloc.br_multi_xfer_reg_fwd.br_multi_xfer_checks_sendable_data_impl_pop.gen_backpressure_checks.gen_data_stability_checks.gen_data_known_checks[1].data_known_a`
- [`data_shifted_a`](../bedrock-rtl/rtl/br_multi_xfer_checks_sendable_data_impl.sv#L71) *(implementation)*: `(sendable > receivable) |=> (data_masked == $past(data_shifted))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.gen_multi_alloc_ports.gen_reg_alloc.br_multi_xfer_reg_fwd.br_multi_xfer_checks_sendable_data_impl_pop.gen_backpressure_checks.gen_data_stability_checks.data_shifted_a`

## br_fifo_shared_dynamic_ptr_mgr.sv

[`bedrock-rtl/rtl/br_fifo_shared_dynamic_ptr_mgr.sv`](../bedrock-rtl/rtl/br_fifo_shared_dynamic_ptr_mgr.sv) · Upstream RTL · 3 assertions

- [`no_head_conflict_a`](../bedrock-rtl/rtl/br_fifo_shared_dynamic_ptr_mgr.sv#L51) *(implementation)*: `((head_ready[i] && head_valid[i]) && (head_ready[j] && head_valid[j])) |-> (head[i][(ReadPortIdWidth - 1):0] != head[j][(ReadPortIdWidth - 1):0])`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_multi_rport_checks.gen_inter_fifo_checks[0].gen_inter_fifo_checks_inner[1].no_head_conflict_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_multi_rport_checks.gen_inter_fifo_checks[0].gen_inter_fifo_checks_inner[2].no_head_conflict_a`
  - `br_fifo_shared_dynamic_ptr_mgr_inst.gen_multi_rport_checks.gen_inter_fifo_checks[1].gen_inter_fifo_checks_inner[2].no_head_conflict_a`

## br_fifo_shared_dynamic_push_ctrl_credit.sv

[`bedrock-rtl/rtl/br_fifo_shared_dynamic_push_ctrl_credit.sv`](../bedrock-rtl/rtl/br_fifo_shared_dynamic_push_ctrl_credit.sv) · Upstream RTL · 3 assertions

- [`no_internal_push_overflow_a`](../bedrock-rtl/rtl/br_fifo_shared_dynamic_push_ctrl_credit.sv#L192) *(implementation)*: `internal_push_valid[i] |-> internal_push_ready[i]`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.gen_wport_impl_asserts[0].no_internal_push_overflow_a`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.gen_wport_impl_asserts[1].no_internal_push_overflow_a`
- [`dealloc_count_lte_max_pop_credit_a`](../bedrock-rtl/rtl/br_fifo_shared_dynamic_push_ctrl_credit.sv#L194) *(implementation)*: `dealloc_count <= PopCreditMaxChange`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.dealloc_count_lte_max_pop_credit_a`

## br_delay.sv

[`bedrock-rtl/rtl/br_delay.sv`](../bedrock-rtl/rtl/br_delay.sv) · Upstream RTL · 1 assertion

- [`delay_a`](../bedrock-rtl/rtl/br_delay.sv#L62) *(implementation)*: `##(NumStages) (out == $past(in,NumStages))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.br_tracker_freelist_inst.br_delay_dealloc_count.gen_pos_delay.delay_a`

## br_delay_nr.sv

[`bedrock-rtl/rtl/br_delay_nr.sv`](../bedrock-rtl/rtl/br_delay_nr.sv) · Upstream RTL · 1 assertion

- [`delay_a`](../bedrock-rtl/rtl/br_delay_nr.sv#L57) *(implementation)*: `##(NumStages) (out === $past(in,NumStages))`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.gen_initial_credit_delay.br_delay_nr_rst.gen_pos_delay.delay_a`

## br_fifo_shared_dynamic_push_ctrl.sv

[`bedrock-rtl/rtl/br_fifo_shared_dynamic_push_ctrl.sv`](../bedrock-rtl/rtl/br_fifo_shared_dynamic_push_ctrl.sv) · Upstream RTL · 1 assertion

- [`full_push_acceptance_a`](../bedrock-rtl/rtl/br_fifo_shared_dynamic_push_ctrl.sv#L213) *(implementation)*: `((|push_valid) && (alloc_sendable >= request_count)) |-> (request_count == grant_count)`
  - `br_fifo_shared_dynamic_push_ctrl_credit_inst.br_fifo_shared_dynamic_push_ctrl.full_push_acceptance_a`

## br_fifo_shared_read_xbar.sv

[`bedrock-rtl/rtl/br_fifo_shared_read_xbar.sv`](../bedrock-rtl/rtl/br_fifo_shared_read_xbar.sv) · Upstream RTL · 1 assertion

- [`expected_read_latency_a`](../bedrock-rtl/rtl/br_fifo_shared_read_xbar.sv#L186) *(implementation)*: `pop_rd_data_fifo_id_valid == pop_rd_data_valid`
  - `br_fifo_shared_pop_ctrl_ext_arbiter_inst.br_fifo_shared_read_xbar.expected_read_latency_a`
