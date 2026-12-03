# Our solution

Spoilers: try the exercises first.

This directory is the exercise's bench with our lemmas and ranks added.

| File | What it holds |
|---|---|
| `fifo_checker.sv` | Exercise 2: the 25 strengthening lemmas (`ast_LEM_*`), bound to `fifo_top`, with the ghost state they read |
| `fifo_liveness_layer.sv` | Exercise 3: the liveness layer: the ranks, their lemmas (`ast_LEM_LIV*`), a tracked-drain liveness target of its own (`ast_TRACKED_DRAIN_LIVE`), and the `-helpful` guards. `fifo_checker.sv` instantiates it under `FIFO_LIVENESS` |
| `project.bl`, `files.fl`, `directives.txt`, `orchestrator.json` | The configuration: the exercise's, plus the two files above, their assertions and a `rank` line per liveness target |

Nothing in the RTL, the harness or the existing assertions changes, and the
solution adds no assumption.

```sh
cd solution
bitlevel-compile project.bl
bitlevel-analyze .bitlevel_cache --orchestrator orchestrator.json --prove \
  --workers 8 --timeout 20m --results-dir out
```

Expected: `--prove: COMPLETE`, 419 of 419 assertions `pass`: the 382 safety
assertions, the 25 lemmas, the liveness layer's 9 lemmas, and the 3 liveness
targets, each `pass` with engine `rank`.

## Exercise 2: 25 lemmas

The checker keeps ghost state that makes the FIFO's hidden structure explicit:

- **Ownership:** which FIFO owns each entry of the shared pool, and which
  entries are free, staged or allocated. The lemmas tie it to the freelist's
  own state (`ast_LEM_FREELIST`, `ast_LEM_OWNER`, `ast_LEM_INTEGRATION_PARTITION`).
- **Position stamps:** each entry's place in its FIFO, so each linked list's
  pointer chain becomes arithmetic order (`ast_LEM_HEAD`, `ast_LEM_TAIL`,
  `ast_LEM_LINK`, `ast_LEM_WINDOW`, `ast_LEM_LISTS`).
- **Conservation:** entries, counts and credits add up
  (`ast_LEM_COUNT`, `ast_LEM_CONSERVE`, `ast_LEM_CREDIT`, `ast_LEM_RECEIVER_OCCUPANCY`).
- **The scoreboard:** its tracked beat agrees with the FIFO's contents
  (`ast_LEM_SCOREBOARD_*`).

Once these hold, the liveness engines prove both liveness targets on their
own: `no_deadlock_pop_a` by k-liveness, `push_credit_deadlock_a` by L2S IC3.
To run the lemmas alone, delete the `+define+FIFO_LIVENESS` and
`fifo_liveness_layer.sv` lines from `files.fl`, and everything from
`# Exercise 3` on in `directives.txt`.

## Exercise 3: three ranks

Each `rank` line in `directives.txt` turns a liveness target into safety
obligations: the rank never climbs, and each fairness event makes it drop.
When the obligations hold, the target reads `pass` with engine `rank`, and
the proof is safety properties that replay in any tool.

| Target | Rank | Why it works |
|---|---|---|
| `no_deadlock_pop_a` | `liv_rank`, a phase ladder: 3 the FIFO is empty, 2 it waits for `pop_ready`, 1 it waits for a grant, 0 popped | Each fairness assumption collapses the rank. The `-helpful` guards say which fairness record helps when: a grant only helps while its FIFO has a request |
| `ast_TRACKED_DRAIN_LIVE` (the layer's own: a tracked entry eventually drains) | The pair (entries ahead of it, `liv_rank`) | Each pop ahead of the tracked entry lowers the first; the ladder handles the last step |
| `push_credit_deadlock_a` | The checker's credit count | It holds by the monitor's own arithmetic: the goal is met on the trigger cycle or the next, so every obligation holds whatever the rank |

## Measured

On a 10-core Apple-silicon Mac with bitlevel 0.7.0, 8 workers, each compile
about 1 s:

| Run | Result | Wall time |
|---|---|---|
| `exercise/`, no lemmas, `--prove --timeout 300` | INCOMPLETE: 73 of 382 safety assertions `bounded_pass`; `no_deadlock_pop_a` open, `push_credit_deadlock_a` conditional | 5 min (its budget) |
| `solution/`, the 25 lemmas alone | COMPLETE, 407 of 407; both liveness targets `pass` (k-liveness, L2S IC3) | 26 s |
| `solution/` | COMPLETE, 419 of 419; all three liveness targets `pass` via `rank` (all 35 rank obligations pass) | 16 s |

Your times depend on your machine and its load; the results should not.
