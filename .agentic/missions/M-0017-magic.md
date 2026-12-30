# M-0017: Magic

Status: accepted
Board: https://github.com/Jurzo/noname-rpg/issues/34

## Goal

Magic is a third way to fight that feels different from the bow: strong against groups, and
limited by focus instead of time.

## Not included

- More spells, damage types such as fire, enchanting and the skill path.

## Acceptance

- P1: A bolt costs 10 focus and does 15 damage. A blast costs 30 focus and hits every enemy
  within 2.5 m of the aim point once, for 20. Check: a new test
- P2: Without enough focus the spell doesn't start, and the player sees why. Check: a new
  test, and a screenshot
- P3: Focus refills by 5 points per second up to 100, and is shown beside health and
  stamina. Check: a new test, and a screenshot
- P4: Spells don't go through walls. Check: a new test
- P5: Spells never hide an enemy's warning. Check: screenshots of a blast on three rushers
- P6: Each of the three weapons has a moment where it is the best choice. Check: owner
  plays it

## Plan

Needs M-0016, which brings shooting and switching. The bolt and focus are in
`docs/features/combat/design.md`. The blast isn't designed yet. It is a proposal that the
owner accepts with this mission:

- The light attack button shoots a bolt, and the heavy one casts a blast at the aim point,
  up to 10 m away. The ground shows where for 0.4 s before it hits.
- With a controller, the blast lands on the nearest enemy in the direction of the aim, or
  6 m away if there is none.

Violet and blue-green light means magic, as in the hub's look.

Project skills to read first: `game-visuals`, `game-feel`, `godot-shaders`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30. Nothing is built yet.
- Next: build it after M-0016.
- Tried and rejected: nothing yet.
