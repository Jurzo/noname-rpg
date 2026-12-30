# M-0018: An enemy that shoots, and fights in the forest

Status: accepted
Board: https://github.com/Jurzo/noname-rpg/issues/35

## Goal

Fights ask for more than running at the enemy: a shooter keeps its distance while rushers
close in, among trees that give cover. The game leaves the test room for the forest.

## Not included

- A generated forest, the hub and the portal (M-0011, M-0012).
- Brutes and enemy modifiers.

## Acceptance

- P1: A shooter keeps 6 to 10 m from its target, backs off when the player comes close, and
  looks for a place it can shoot from. Check: a new test
- P2: Every shot shows a warning of at least 0.5 s, and can be dodged or blocked by a tree.
  Check: a new test
- P3: A heavy attack interrupts it, as it does a rusher. Check: a new test
- P4: Rushers and shooters are told apart at a glance. Check: screenshot
- P5: The forest has three fights that grow harder with the distance, and whatever looks
  solid is solid. Check: a new test, and owner plays it
- P6: Enemies find their way in the forest and don't get stuck. Check: a new test
- P7: At 1920×1080 on the owner's computer, the hardest fight stays well under 16.7 ms per
  frame. Check: measured as in M-0005
- P8: Mixed fights are fair, and switching weapons helps. Check: owner plays it

## Plan

Needs M-0017. Proposals that the owner accepts with this mission:

- A shooter has 20 health, does 10 damage and shoots every 2 s. Its shot is slow enough to
  step away from: 9 m/s.
- The game starts in the forest. The test room stays, as a scene to open on its own.
- Dying starts the forest over, until there is a hub.

The forest is a fixed one of about 60 × 60 m, built from the approved concept
(`scenes/concepts/forest/`) and `docs/features/portals/design.md`. M-0011 puts the
portal in it. Move what rushers and shooters share, such as noticing and finding the way,
into one place.

Project skills to read first: `game-ai`, `level-design`, `godot-3d-essentials`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30. Nothing is built yet.
- Next: build it after M-0017.
- Tried and rejected: nothing yet.
