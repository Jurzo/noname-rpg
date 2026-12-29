# AGENTS.md

The single rulebook for this repository, for people and agents. Tool-specific
files such as `CLAUDE.md` only point here. Owner: @Jurzo.

This is a first version, adapted from
[kauppa-rs](https://github.com/Jurzo/kauppa-rs). Keep it short: if a rule must
hold, put it in `tools/check.py`, not only in prose.

## What this is

A Godot 4.8 game project. No game design has been decided yet. Don't invent
any: genre, camera, controls, story and art direction come from the owner.

| What | Where |
| --- | --- |
| Scenes and the scripts attached to them | `scenes/` |
| Tests | `tests/test_*.gd` |
| Project tooling | `tools/` |
| Game design: overview and one note per feature | `docs/GDD.md`, `docs/features/` |
| Missions and decisions, the source of truth | `.agentic/` |
| The owner's view of the missions | [Board](https://github.com/users/Jurzo/projects/2) |

Add folders when something needs them, and add them to this table.

## Commands

```
python tools/check.py
python tools/board.py M-NNNN
```

The first is the one gate, and CI runs the same script. The second mirrors a
mission to the board.

The check covers the mission files, the Godot version, the import, every
script's compilation, the tests, and that the main scene starts. Any error or
warning Godot prints fails it.

It finds Godot from the `GODOT` environment variable, a git-ignored
`.godot-bin` file holding the path, or `godot` on PATH. The version is pinned
in `.godot-version`.

## Workflow

Follow [.agentic/workflow.md](.agentic/workflow.md). In short: agree on a
mission, work on a branch, prove each acceptance item, open a pull request, have
[another agent review it](.agentic/review.md), and the owner approves the merge.

## Godot conventions

- GDScript with static types. Untyped declarations and the other warnings
  listed in `project.godot` are errors. Fix them; don't lower or ignore them.
- Commit the `.uid` and `.import` files Godot creates beside scripts and
  assets. Never commit `.godot/`.
- Move or rename a file together with its `.uid` or `.import` file, then run
  the check, which catches broken references.
- Keep `.tscn` and `.tres` files in text format. After editing one by hand, run
  the check. Two branches shouldn't edit the same scene at once, because scenes
  merge badly.
- Keep rules that can be tested without a scene in plain scripts, apart from
  the nodes that show them.
- The check can't judge how something looks, sounds or feels. Run the game,
  attach screenshots and a recording to the pull request, and ask the owner to
  play it.

## Tests

A test file extends `res://tests/test_case.gd` and has methods named `test_*`,
which use `check` and `check_eq`. The runner is `tests/run_tests.gd`.
