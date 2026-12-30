# M-0014: Build a smelter and a forge, and make a copper sword

Status: accepted
Board: https://github.com/Jurzo/noname-rpg/issues/31

## Goal

What the player brought home becomes a better sword, and the next trip is easier because of
it. This closes the loop.

## Not included

- Station upgrades, armour, tools and other weapons.
- The smithing skill path, and enchanting.

## Acceptance

- P1: The smelter and the forge are built on fixed plots, for materials from the chest.
  Check: a new test
- P2: The smelter turns copper ore into ingots, and the forge turns ingots into a copper
  sword. Nothing is used up unless the result fits. Check: a new test
- P3: The copper sword defeats a rusher in two light hits instead of three, or in one heavy
  hit instead of two. Check: a new test
- P4: Each station shows what it needs and what the player has. Check: screenshot
- P5: The copper sword looks different in the hand. Check: screenshot
- P6: The first sword takes one or two trips, and the next fight feels easier. Check:
  owner plays from the start until the sword is used

## Plan

Needs M-0013. Smithing and stations aren't designed yet, so these are proposals that the
owner accepts with this mission:

| Thing | Costs |
|---|---|
| Smelter | 10 stone, 10 wood |
| Forge | 20 stone, 10 wood |
| Copper ingot | 2 copper ore, 1 wood |
| Copper sword: 15 light and 35 heavy damage | 5 ingots, 2 wood |

- Making something is instant.
- The old sword goes into the chest, and swords are swapped there.

Recipes are data files, like weapons. The looks of both stations are in
`docs/features/hub/design.md`. Write a design note for smithing and stations in the same
pull request.

Project skills to read first: `survival-crafting`, `godot-resources`, `game-ui-ux`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30. Nothing is built yet.
- Next: build it after M-0013.
- Tried and rejected: nothing yet.
