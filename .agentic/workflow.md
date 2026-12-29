# Workflow

Two kinds of files live here:

- `missions/M-NNNN-slug.md`: one piece of work, what proves it, and where it
  stands. Copy `missions/TEMPLATE.md`.
- `decisions/D-NNNN-slug.md`: one question, and the owner's answer. Copy
  `decisions/TEMPLATE.md`.

Ids count up and are never reused.

## When a mission is needed

Any new feature, or any change to how the game behaves. Typos, comments and
small fixes with an obvious result go straight to a pull request.

## Steps

1. **Agree.** Draft the mission. The owner accepts it, and its status becomes
   `accepted`. A clear request from the owner to build it counts as acceptance.
2. **Build.** Work on a branch named `m-NNNN-slug`. Every acceptance item names
   its check: a test where possible, otherwise what the owner looks at.
3. **Verify.** `python tools/check.py` passes, without lowering a check.
4. **Hand over.** Open a pull request with the template filled in, and put the
   result and evidence for every acceptance item in it.
5. **Merge.** The owner approves each merge, in chat or on GitHub. Nobody merges
   past a failing check.

For a bug, first write a test that fails because of it, or exact steps to see
it. Then fix it, and leave unrelated code alone.

## State

The mission's State section is the handoff record: the next agent resumes from
it, not from chat history. Update it in the same commit as the work, and before
stopping. When the mission ends, record what was delivered and set the status
to `done` or `dropped`.

## Ask first

Write a decision with options and a recommendation, and wait for the owner's
answer, before you:

- decide game design that the mission doesn't settle
- add an addon, another dependency, or third-party art or sound (record its
  license)
- change the Godot version, renderer, language or target platforms
- change the format of saved games
- change `AGENTS.md`, this file, `tools/check.py`, the CI workflow or the
  warning settings in `project.godot`

A direct request from the owner is an answer; record it only if later work
needs to know why. When a decision sets a lasting rule, add the rule to
`AGENTS.md` or to the check in the same pull request.

## Stop and ask

- the same check still fails after three attempts to fix it
- you can't explain why the change is correct
- the work has grown past the mission
