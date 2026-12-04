# Our solution

Spoilers: try the exercises first.

This directory is the exercise's bench with our 25 strengthening lemmas added.

| File | What it holds |
|---|---|
| `fifo_checker.sv` | The 25 lemmas (`ast_LEM_*`), bound to `fifo_top`, with the ghost state they read |
| `project.bl`, `files.fl`, `directives.txt` | The exercise's configuration, plus the checker and one line asserting its lemmas |

Nothing in the RTL, the harness or the existing assertions changes, and the
solution adds no assumption.

```sh
cd solution
bitlevel-compile project.bl
bitlevel-analyze .bitlevel_cache --prove --workers 8 --timeout 20m --results-dir out
```

Expected: `--prove: COMPLETE`, 409 of 409 assertions `pass`: the 382 safety
assertions, the 25 lemmas, and both liveness targets.

## The lemmas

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

With these in place, bitlevel's liveness engines prove both liveness targets
in the same run; no ranking argument is needed.

## Measured

On a 10-core Apple-silicon Mac with bitlevel 0.7.0, 8 workers, each compile
about 1 s:

| Run | Result | Wall time |
|---|---|---|
| `exercise/`, `--prove --timeout 300` | INCOMPLETE: 73 of 382 safety assertions `bounded_pass`; `no_deadlock_pop_a` open, `push_credit_deadlock_a` conditional | 5 min (its budget) |
| `solution/` | COMPLETE, 409 of 409; both liveness targets `pass` (k-liveness) | 19 s |

Your times depend on your machine and its load; the results should not.
