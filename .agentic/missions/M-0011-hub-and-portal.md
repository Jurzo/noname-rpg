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

- Paused on 2026-12-30: the owner asked for work to stop once the boss (M-0019) is merged.
  Continue only when the owner says so. The branch is `claude/project-thread-2zjtb6`, cut
  from the boss's branch at 22f7f29.
- Done: accepted by @Jurzo in chat on 2026-12-30. Only a first refactoring is there, and
  nothing in the game works differently yet, except that the forest now has its portal ring.
  `scenes/places/place_kit.gd` holds what the hub and the forest share (making things solid,
  closing the edge), taken out of `forest_kit.gd`. `scenes/hub/hub_kit.gd` holds the pieces
  of the hub, taken out of the concept's `hub_art.gd`. `python tools/check.py` hasn't been
  run on it. `tests/test_hub_concept.gd` still opens `hub_early.tscn`, which is deleted
  because the game's hub is to replace it, and the hub's design note still names it.
- Next, as planned and not built:
  - `scenes/hub/`: the early hub's layout (the old `_early` in `hub_art.gd` before this
    branch), a fence around it, and trees outside. Roofs must be marked soft, or
    `make_solid` puts walls under the eaves.
  - A `Place` for the hub and the forest, and a script on the main scene that takes one out
    of the tree and puts the other in. Both are built at the start, because the forest takes
    0.6 s. The one outside the tree must be freed at the end.
  - The "use" button (F and X), its text on the screen, and a swirl that covers the change.
  - On leaving, the forest's enemies are made anew without the defeated ones, so that
    survivors are back in their places with full health, as the boss is. Shots in flight go.
  - `SeeThrough` must make things solid again when they leave the tree, and `player_look.gd`
    must stand the player up and give the outline back after a defeat.
  - Health refills over a few seconds in the hub, a moment after arriving, so that P2 holds.
  - Tests that open `main.tscn` and expect the forest need a helper that goes there.
- Tried and rejected: nothing yet.
