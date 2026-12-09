# Liveness properties

The two liveness targets the exercise asserts, both from upstream's FPV
monitors, and the fairness assumptions they rest on. Expressions are shown
without their clocking: each is sampled on `posedge clk` and disabled during
reset. Instance paths are below the FIFO instance,
`fifo_top.br_fifo_shared_dynamic_ctrl_push_credit_inst`.

The 382 safety assertions are in [safety.md](safety.md).

## The targets

### no_deadlock_pop_a

[`bedrock-rtl/rtl/br_fifo_shared_dynamic_basic_fpv_monitor.sv`, line 88](../bedrock-rtl/rtl/br_fifo_shared_dynamic_basic_fpv_monitor.sv#L88) · instance `monitor.fv_checker.no_deadlock_pop_a`

```
fv_push_vr[fv_wr_port] |-> s_eventually pop_valid[fv_fifo_id]
```

A push to a FIFO is eventually followed by a valid pop from that FIFO: no
FIFO holding data stalls forever. `fv_fifo_id` and `fv_wr_port` are a FIFO
and a write port chosen freely and held stable
([lines 49–50](../bedrock-rtl/rtl/br_fifo_shared_dynamic_basic_fpv_monitor.sv#L49)), so the
check covers every FIFO and port. `fv_push_vr[n]` is an accepted push on
port `n` to that FIFO
([line 56](../bedrock-rtl/rtl/br_fifo_shared_dynamic_basic_fpv_monitor.sv#L56)).

### push_credit_deadlock_a

[`bedrock-rtl/rtl/br_credit_receiver_fpv_monitor.sv`, line 86](../bedrock-rtl/rtl/br_credit_receiver_fpv_monitor.sv#L86) · instance `monitor.fv_credit.push_credit_deadlock_a`

```
$countones(push_valid) != push_credit |-> s_eventually (fv_credit_cnt != 'd0)
```

Whenever the sender's credit balance changes, the sender eventually holds a
credit again: the FIFO never leaves the push side without credits for good.
`fv_credit_cnt` is the monitor's model of the sender's credits
([line 48](../bedrock-rtl/rtl/br_credit_receiver_fpv_monitor.sv#L48)).

## The fairness assumptions

A liveness target needs its environment to make progress. These upstream
assumptions say the environment does, and the targets rest on them.

| Assumption | Source | Instances | Says |
|---|---|---|---|
| `pop_ready_liveness_a` | [`br_fifo_shared_dynamic_basic_fpv_monitor.sv`, line 86](../bedrock-rtl/rtl/br_fifo_shared_dynamic_basic_fpv_monitor.sv#L86) | `monitor.fv_checker.gen_ast[0..2]`: one per FIFO | Each FIFO's reader is eventually ready: `s_eventually pop_ready[i]` |
| `arb_grant_eventually_a` | [`ext_arb_fv_monitor.sv`, line 32](../bedrock-rtl/rtl/ext_arb_fv_monitor.sv#L32) | `monitor.fv_arb.gen_arb[0..1].gen_arb_request[0..2]`: one per read port and FIFO | The external arbiter eventually grants every request: `arb_request[r][f] \|-> s_eventually arb_grant[r][f]` |
| `credit_withhold_liveness_a` | [`br_credit_receiver_fpv_monitor.sv`, line 61](../bedrock-rtl/rtl/br_credit_receiver_fpv_monitor.sv#L61) | `monitor.fv_credit` | Credits are not withheld forever: `s_eventually (credit_withhold_push < fv_max_credit)` |
| `push_credit_stall_liveness_a` | [`br_credit_receiver_fpv_monitor.sv`, line 62](../bedrock-rtl/rtl/br_credit_receiver_fpv_monitor.sv#L62) | `monitor.fv_credit` | Credit returns are not stalled forever: `s_eventually !push_credit_stall` |

`arb_grant_eventually_a` is sound only because the requester keeps asking
until granted; upstream checks that as the safety assertion
`arb_req_hold_until_grant_a`
([line 30](../bedrock-rtl/rtl/ext_arb_fv_monitor.sv#L30)), one of the 382.
