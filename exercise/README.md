# The exercise bench

Start your agent here and give it the prompts in the top-level
[README](../README.md#exercises).

| File | What it holds |
|---|---|
| `project.bl` | The project: top `fifo_top`, the file list and the directives |
| `files.fl` | The bedrock-rtl sources, the harness, and the defines that turn on upstream's assertions |
| `directives.txt` | Clock and reset, and which properties are asserted |

`directives.txt` asserts 382 safety assertions (the design's and upstream's
monitors' checks, the scoreboard's two, and the six reset-output checks in
`harness/fifo_env.sv`) and two liveness targets, `no_deadlock_pop_a` and
`push_credit_deadlock_a`. Upstream's assumptions keep their role; covers
are off. [`../properties/`](../properties/) lists every one, with its source.

Your agent adds its lemmas here. Leave the design and the harness as they
are: a proof that changes them proves something else.
