# M-0011: Walk from the hub into the forest and back

Status: accepted
Board: https://github.com/Jurzo/noname-rpg/issues/28

## Goal

The game starts at home. The player walks through the first portal into a forest, fights
there, and comes back. It is the frame that the rest of M3 fills in.

## Not included

- A generated world (M-0012). The forest is the fixed one of M-0018 until then.
- Gathering, stations, storage and saving (M-0013 to M-0015).
- Making portals, and more than one portal.

## Acceptance

- P1: The game starts in the early hub, and what looks solid there is solid. Check: a new test
- P2: The portal leads to the forest and back, and the player arrives beside it with the
  same health. Check: a new test
- P3: Defeated enemies are still gone after going home and returning. Check: a new test
- P4: At zero health the player wakes in the hub with full health. Check:
  `tests/test_defeat.gd`
- P5: Travelling takes under 1 second on the owner's computer. Check: measured
- P6: Going through the portal feels like stepping into another world, and the hub feels
  like home. Check: owner plays it

## Plan

Needs M-0019: fighting comes first (D-0005). Proposals that the owner accepts with this mission:

- The hub is the approved early version: a straw hut, a chest, a campfire and the portal.
- One new "use" button, F or the controller's X, for the portal and later for stations
  and the chest. A short text shows what it does.
- Health refills in the hub.
- The test room stays, as a scene to open on its own.

The hub and the forest follow the looks in `docs/features/hub/design.md` and
`docs/features/portals/design.md`. Reuse what the concept scenes made. Players, the hub and
the world are kept apart, so that co-op stays possible (D-0004). The camera must move
further back for the giant trees, as `docs/features/camera-and-controls/design.md` says.

Project skills to read first: `godot-nodes-scenes`, `godot-3d-essentials`,
`input-systems`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30. Nothing is built yet.
- Next: build it after M-0019.
- Tried and rejected: nothing yet.
