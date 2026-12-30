# M-0017: Magic

Status: in progress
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

- Done: accepted by @Jurzo in chat on 2026-12-30. The staff, the bolt, the blast and focus
  are built, with tests for P1 to P4 in `tests/test_magic.gd` and the devices in
  `tests/test_input_map.gd`. Pictures for P2, P3 and P5 are in the project thread.
- Next: the owner plays it (P6), then approves the merge.
- Choices the mission didn't settle, for the owner to judge: the third weapon is a staff,
  and its crystal goes dark without focus for a bolt; "Not enough focus" shows above the
  character; the bolt flies 12 m at 22 m/s and bends to enemies like an arrow; the 2.5 m
  count to an enemy's side; a blast lands in front of a wall; with a controller it looks for
  enemies up to 30 degrees to each side; focus also refills during spells; neither spell
  interrupts enemies; the player may dodge as soon as a spell is cast; and all wind-ups and
  recoveries.
- For P5, a blast stays flat on the ground: a rim, a ring and a short wave, drawn under the
  red of a warning. Only its small sparks and a brief light rise above it.
- Simulated fights against three rushers from the 10 places of
  `tests/test_weapon_fights.gd`, starting with full focus: the staff ends with 97 health on
  average after 3.4 s without avoiding attacks, and 100 after 3.6 s when it dodges. The
  sword had 57 after 4.0 s and the bow 78 after 6.9 s. The staff spent 73 focus, which takes
  about 15 s to refill, so it wins one group fast but not the next one. The simulation was a
  one-off, and the computer aims perfectly.
- `Stamina` became `Reserve`, which holds stamina and focus.
- Tried and rejected: nothing yet.
