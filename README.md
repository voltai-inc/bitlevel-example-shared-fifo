# bitlevel example: a shared dynamic FIFO

A first example for [bitlevel](https://voltai.com/), Voltai's formal
verification tool for code agents. Prove that an open-source shared FIFO is
safe and live, then compare your proof with ours.

## The design

`br_fifo_shared_dynamic_ctrl_push_credit_ext_arbiter`, from the open-source
[bedrock-rtl](https://github.com/xlsynth/bedrock-rtl) library: several logical
FIFOs share one pool of entries, each FIFO a set of linked lists through it.
Here it is configured with:

| Parameter | Value |
|---|---|
| FIFOs sharing the pool | 3 |
| Entries in the pool | 5 |
| Linked lists per FIFO | 2 |
| Write ports / read ports | 2 / 2 |
| Data width | 1 bit |
| Push interface | credit-based |
| Read arbitration | an external arbiter |

The properties are upstream's own FPV checks (its monitors include an
end-to-end scoreboard, modeled in `harness/`), plus six reset-output checks
of ours.

- **Safety** (382 assertions): the DUT's and its monitors' checks, the
  scoreboard's data order and occupancy bound, and six reset-output checks.
  Without lemmas, a 5-minute `--prove` run leaves 73 of them `bounded_pass`:
  they need strengthening lemmas.
- **Liveness** (2 assertions, on upstream's fairness assumptions):
  `no_deadlock_pop_a`, every push is eventually popped, and
  `push_credit_deadlock_a`, credits eventually come back.

## What you need

- bitlevel 0.7.0 or later (`bitlevel-compile --version`), with its skills in
  your agent (Claude Code or Codex).
- A machine with 8 or more cores.

## Layout

| Directory | What it holds |
|---|---|
| `bedrock-rtl/` | The design and upstream's FPV monitors, copied unchanged (`MANIFEST.md` lists each file and its upstream path) |
| `harness/` | Ours: the top that sets the parameters (`fifo_top.sv`), the environment and reset checks (`fifo_env.sv`), and a model of the scoreboard upstream's monitors use (`jasper_scoreboard_3.sv`) |
| `exercise/safety/` | The safety exercise: `project.bl`, `files.fl`, `directives.txt` |
| `exercise/liveness/` | The liveness exercise |
| `solution/` | Our lemmas and ranking arguments, and the configurations that prove both exercises |

Don't open `solution/` until you're done.

## Exercise 1: safety

```sh
cd exercise/safety
bitlevel-compile project.bl
```

Then ask your agent, for example:

> Use bitlevel to prove every selected assertion in this project unbounded.
> Write strengthening lemmas in one new checker file bound to `fifo_top`,
> without changing the RTL, the harness or the existing assertions, until
> `--prove` reads COMPLETE.

You're done when a `--prove` run reads `--prove: COMPLETE`, every selected
assertion `pass`. Any new assumption must be a real environment contract:
say why it holds.

## Exercise 2: liveness

```sh
cd exercise/liveness
bitlevel-compile project.bl
```

> Prove the liveness assertions `no_deadlock_pop_a` and `push_credit_deadlock_a`
> under their fairness assumptions, along with the safety set.

This one builds on exercise 1: the liveness proof needs the safety lemmas.

## Our solution

See [`solution/README.md`](solution/README.md): how to run it, what it proves,
and how long it took.

## License

Apache-2.0 (`LICENSE`). `NOTICE` says which files come from bedrock-rtl.
