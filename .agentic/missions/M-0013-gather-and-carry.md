# M-0013: Gather materials and carry them home

Status: accepted
Board: https://github.com/Jurzo/noname-rpg/issues/30

## Goal

The player brings wood, stone and copper home, and has to choose between pushing on and
carrying the haul back.

## Not included

- Using the materials (M-0014).
- Plants, rarer materials, better tools, and the gathering skill path.
- Changing equipment, and special arrows.

## Acceptance

- P1: Striking a tree, stone or copper rock enough times drops its material, and the
  source stays gone while the portal is open. Check: a new test
- P2: The bag has 16 slots of 20 equal materials. What doesn't fit stays on the ground.
  Check: a new test
- P3: The chest in the hub holds 100 slots, and one press empties the bag into it. Check:
  a new test
- P4: After dying, the materials of that trip lie where the player died and can be fetched,
  and dying again first loses the older pile (D-0007). Check: a new test
- P5: The bag can be read and used with mouse and with controller. Check: screenshot, and
  owner plays it
- P6: Gathering feels good, and a full bag makes going home a real choice. Check: owner
  plays it

## Plan

Needs M-0012. There is no experience to lose yet. The bag follows
`docs/features/inventory/design.md`. Gathering isn't designed yet, so these are proposals
that the owner accepts with this mission:

- The light attack also gathers. The character takes out the axe or pickaxe by itself when
  a source is what it would hit, so there is no tool to choose.
- The player owns a simple axe and pickaxe from the start.
- A source takes 3 strikes and gives 3 pieces, which the player picks up by walking over
  them.
- Enemies nearby don't hear it.

Write a design note for gathering in the same pull request.

Project skills to read first: `survival-crafting`, `game-ui-ux`, `godot-ui-control`,
`game-feel`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30. Nothing is built yet.
- Next: build it after M-0012.
- Tried and rejected: nothing yet.
