# Workflow

Two kinds of files live here:

- `missions/M-NNNN-slug.md`: one piece of work, what proves it, and where it
  stands. Copy `missions/TEMPLATE.md`.
- `decisions/D-NNNN-slug.md`: one question, and the owner's answer. Copy
  `decisions/TEMPLATE.md`.

Ids count up and are never reused.

The files are the source of truth. The owner follows progress on the
[board](https://github.com/users/Jurzo/projects/2), which mirrors them: every
mission links to its board item, a GitHub issue, in its `Board:` line.

## When a mission is needed

Any new feature, or any change to how the game behaves. Typos, comments and
small fixes with an obvious result go straight to a pull request.

## Steps

1. **Agree.** Draft the mission and run `python tools/board.py M-NNNN`, which
   creates its board item. The owner accepts it in chat, and that is enough: no
   signature or approval file. A clear request to build it counts too.
2. **Build.** Work on a branch named `m-NNNN-slug`. Every acceptance item names
   its check: a test where possible, otherwise what the owner looks at.
   If it changes how the game looks, sounds or feels, one item is for the owner
   to play it.
3. **Verify.** `python tools/check.py` passes, without lowering a check.
4. **Hand over.** Open a pull request with the template filled in, and put the
   result and evidence for every acceptance item in it. Put `Closes #N` in it,
   with the number of the board item. If the change can be seen or felt, add
   screenshots and a recording, and say what the owner should play and try.
5. **Review.** Unless it holds only documents, an agent that didn't write the
   change reviews it, as described in [review.md](review.md). Ask the owner to
   merge when the result is `ready for the owner`, and link it. If the two
   agents still disagree after two rounds, the owner decides.
6. **Merge.** The owner approves each merge, in chat or on GitHub. GitHub blocks
   direct pushes to `main`, and merges whose check fails or that are behind
   `main`.

For a bug, first write a test that fails because of it, or exact steps to see
it. Then fix it, and leave unrelated code alone.

## State

The mission's State section is the handoff record: the next agent resumes from
it, not from chat history. Update it in the same commit as the work, and before
stopping. The last commit of a mission's pull request records what was
delivered and sets the status to `done`.

Run `python tools/board.py M-NNNN` after every status change:

| Status in the file | Column on the board |
| --- | --- |
| `draft` | Backlog |
| `accepted` | Ready |
| `in progress` | In progress |
| `done`, not merged yet | In review |
| `done`, merged | Done, moved by GitHub when the merge closes the issue |
| `dropped` | Done, with the issue closed as not planned |

## Ask first

Write a decision with options and a recommendation, and wait for the owner's
answer, before you:

- decide game design that the mission doesn't settle
- add an addon, another dependency, or third-party art or sound (record its
  license)
- change the Godot version, renderer, language or target platforms
- change the format of saved games
- change `AGENTS.md`, this file, the scripts in `tools/`, the CI workflow or the
  warning settings in `project.godot`

A direct request from the owner is an answer; record it only if later work
needs to know why. When a decision sets a lasting rule, add the rule to
`AGENTS.md` or to the check in the same pull request.

## Stop and ask

- the same check still fails after three attempts to fix it
- you can't explain why the change is correct
- the work has grown past the mission
