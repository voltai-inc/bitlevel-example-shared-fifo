# Bitlevel example: a shared dynamic FIFO

A first example for [Bitlevel](https://voltai.com/), Voltai's formal
verification tool for code agents. Prove that an open-source shared FIFO is
safe and live, then compare your proof with ours.

## The design

![Shared dynamic FIFO block diagram: a sender pushes on two write ports with credits; three FIFOs share a pool of five entries, each FIFO's items linked through a pointer RAM; each FIFO pops to its own reader; external arbiters pick which FIFO uses each read port](docs/shared_fifo.svg)

[`br_fifo_shared_dynamic_ctrl_push_credit_ext_arbiter`](bedrock-rtl/rtl/br_fifo_shared_dynamic_ctrl_push_credit_ext_arbiter.sv),
from the open-source [bedrock-rtl](https://github.com/xlsynth/bedrock-rtl)
library, is three FIFOs sharing one pool of five entries:

- **Push.** Each of the two write ports pushes an item into the FIFO named by
  its `push_fifo_id`. A push spends a credit; the design returns credits on
  `push_credit` as space frees up.
- **Store.** Each push takes a free entry from the freelist. The item goes in
  the data RAM, and the pointer RAM links it behind the last item of its
  list, so a FIFO's items can sit anywhere in the pool.
- **Two lists per FIFO.** Each FIFO keeps two linked lists and alternates
  between them, on push and on pop, so items still leave in order.
- **Pop.** Each FIFO has its own reader: an item leaves when
  `pop_valid && pop_ready`, and `pop_data` is the FIFO's oldest item. There
  are two read ports for three FIFOs, so an external arbiter per port picks
  which FIFO reads next. A popped entry goes back to the freelist.
- **The promise.** Items leave each FIFO in the order they arrived,
  unchanged; and, given readers and arbiters that eventually respond, no
  FIFO or credit stalls forever.

In the diagram's snapshot, FIFO 0 holds A, B and C, pushed in that order, FIFO 1
holds X, and entry 1 is free. FIFO 0's items alternate between its two
linked lists: A and C on list 0, where A's `next` pointer leads to C, and B
on list 1. Pops alternate the same way, from head 0 then head 1, so A, B
and C leave in order.

`harness/fifo_top.sv` instantiates it, with its data and pointer RAMs, at:

| Parameter | Value |
|---|---|
| FIFOs sharing the pool | 3 |
| Entries in the pool | 5 |
| Linked lists per FIFO | 2 |
| Write ports / read ports | 2 / 2 |
| Data width | 1 bit |
| Push interface | credit-based |
| Read arbitration | an external arbiter |

## The properties

The properties are upstream's own FPV checks, an end-to-end scoreboard on
the data (Bitlevel's, in `harness/`), and six reset-output checks of ours.

- **Safety** (382 assertions, listed in
  [`properties/safety.md`](properties/safety.md)): 363 checks built into
  bedrock-rtl's blocks, 11 from upstream's FPV monitors, the scoreboard's
  data order and occupancy bound, and six reset-output checks. Without
  lemmas, a 5-minute `--prove` run leaves 73 of them `bounded_pass`: they
  need strengthening lemmas.
- **Liveness** (2 assertions, listed with the fairness assumptions they rest
  on in [`properties/liveness.md`](properties/liveness.md)):
  `no_deadlock_pop_a`, a push to a FIFO is eventually followed by a pop
  from it, and `push_credit_deadlock_a`, credits eventually come back.

Each entry links to the line that declares it.

## What you need

- Bitlevel 0.7.0 or later (`bitlevel-compile --version`), with its skills in
  your agent (Claude Code or Codex).
- A machine with 8 or more cores.

## Layout

| Directory | What it holds |
|---|---|
| `bedrock-rtl/` | The design and upstream's FPV monitors, copied unchanged (`MANIFEST.md` lists each file and its upstream path) |
| `harness/` | Ours: the top that sets the parameters (`fifo_top.sv`), the environment and reset checks (`fifo_env.sv`), and Bitlevel's scoreboard VIP (`fv_scoreboard.sv`, with `fv_macros.svh`), which checks the FIFO's data order. Upstream's monitor instantiates it through `jasper_scoreboard_3.sv`, a wrapper that supplies the scoreboard module name the monitor uses |
| `exercise/` | The bench: `project.bl`, `files.fl`, `directives.txt`. Safety and liveness are asserted together |
| `solution/` | The same bench with our lemmas, which proves every assertion |
| `properties/` | Every safety and liveness property, with a link to its source |
| `docs/` | The design diagram |

## Exercises

Start your agent, with the bitlevel skills, in `exercise/` and give it each
prompt in turn. The skills supply the method; the prompt says only what
you want. Keep your agent out of `solution/` until you're done.

### Exercise 1: run it

> Run Bitlevel on this project for 3 minutes and tell me what it found.

### Exercise 2: prove it

> Prove every assertion in this project unbounded.

Done when a run reads `--prove: COMPLETE` and both liveness targets `pass`.
`--prove` speaks for the safety assertions; the liveness targets have a
line of their own.

## Our solution

See [`solution/README.md`](solution/README.md): how to run it, what it proves,
and how long it took.

## License

Apache-2.0 (`LICENSE`). `NOTICE` says which files come from bedrock-rtl.
