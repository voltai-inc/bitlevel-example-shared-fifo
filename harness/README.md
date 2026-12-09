# The harness

Ours, not upstream's: what bedrock-rtl leaves to each formal setup.

| File | What it holds |
|---|---|
| `fifo_top.sv` | The top. It instantiates `br_fifo_shared_dynamic_ctrl_push_credit_ext_arbiter` at the parameters of upstream's test port: 3 FIFOs, 5 entries, 2 linked lists per FIFO, 2 write and 2 read ports, 1-bit data |
| `fifo_env.sv` | Bound to `fifo_top`. The environment assumptions (`asm_*`: legal FIFO IDs, and credit, push and grant behavior during reset) and six reset-output checks (`ast_MAIN_RST_*`), both adapted from upstream's formal setup |
| `jasper_scoreboard_3.sv` | A wrapper. Upstream's monitor instantiates a scoreboard by this name that bedrock-rtl doesn't include; the wrapper supplies the name, so upstream's files stay unchanged, and delegates to `fv_scoreboard` |
| `fv_scoreboard.sv`, `fv_macros.svh` | Bitlevel's data-integrity scoreboard VIP, used in its in-order mode: data leaves a FIFO in the order it entered, uncorrupted, with no more beats in flight than the pool and its staging buffer hold |

The harness is part of what is proven. Change it, and the proof is about a
different design or environment.
