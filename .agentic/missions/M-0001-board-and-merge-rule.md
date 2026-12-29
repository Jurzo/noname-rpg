# M-0001: Board and merge rule

Status: done
Board: https://github.com/Jurzo/noname-rpg/issues/1

## Goal

The owner can see the state of the project on a board, agents can read it from
the repository, and nothing reaches `main` with a failing check. Asked for by
the owner in chat on 2026-12-29.

## Not included

- Game content of any kind.
- Changing mission files from the board. The files lead, and the board follows.

## Acceptance

- P1: Every mission links to its own board item. Check: `python tools/check.py`
  fails when the link is missing or shared
- P2: The board shows a mission's status from its file. Check: run
  `python tools/board.py M-0001` after each status change and compare
- P3: GitHub refuses a direct push to `main` and requires the `check` job.
  Check: `gh api repos/Jurzo/noname-rpg/rules/branches/main`
- P4: The workflow says that acceptance in chat is enough, and that changes to
  look and feel come with screenshots, a recording and something to play.
  Check: the owner reads `.agentic/workflow.md`

## Plan

A GitHub project with one issue per mission, a script that mirrors a mission's
status to it, a branch ruleset on `main`, and the owner's answers written into
the workflow.

## State

- Done: ruleset on `main`, board, `tools/board.py`, the link rule in
  `tools/check.py`, and the workflow text.
- Next: the owner reads the workflow (P4) and approves the merge.
- Tried and rejected: nothing.
