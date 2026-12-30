# M-0017: Magic

Status: done
Board: https://github.com/Jurzo/noname-rpg/issues/34

## Goal

Magic is a third way to fight that feels different from the bow: strong against groups, and
limited by focus instead of time.

## Not included

- More spells, damage types such as fire, enchanting and the skill path. Poison and a slow
  came in later, see P7.

## Acceptance

- P1: A bolt costs 10 focus and does 5 damage. A blast costs 30 focus and hits every enemy
  within 2.5 m of the aim point once, for 10. Check: a new test. It was 15 and 20 until P7
- P2: Without enough focus the spell doesn't start, and the player sees why. Check: a new
  test, and a screenshot
- P3: Focus refills by 5 points per second up to 100, and is shown beside health and
  stamina. Check: a new test, and a screenshot
- P4: Spells don't go through walls. Check: a new test
- P5: Spells never hide an enemy's warning. Check: screenshots of a blast on three rushers
- P6: Each of the three weapons has a moment where it is the best choice. Check: owner
  plays it
- P7: Spells do less damage and have effects instead, as the owner asked in chat on
  2026-12-30: "The magic spells could be made less damaging and then have other effects like
  slows, stuns and poison". A bolt poisons for 2 damage a second during 4 s, and a blast
  slows to half speed for 3 s. Both show on the enemy. Check: a new test, and screenshots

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
  are built, with tests for P1 to P4 and P7 in `tests/test_magic.gd` and the devices in
  `tests/test_input_map.gd`. Pictures for P2, P3, P5 and P7 are in the project thread.
- The owner played it and approved the merge in chat on 2026-12-30 (P6): "The magic feels ok
  and you may merge 40". The review of 3baf737 was "ready for the owner".
- Next: nothing. M-0018 builds on it.
- Choices the mission didn't settle, in the version the owner played: the third weapon is a staff,
  and its crystal goes dark without focus for a bolt; "Not enough focus" shows above the
  character; the bolt flies 12 m at 22 m/s and bends to enemies like an arrow; the 2.5 m
  count to an enemy's side; a blast lands in front of a wall; with a controller it looks for
  enemies up to 30 degrees to each side; focus also refills during spells; neither spell
  interrupts enemies; the player may dodge as soon as a spell is cast; and all wind-ups and
  recoveries.
- For P5, a blast stays flat on the ground: a rim, a ring and a short wave, drawn under the
  red of a warning. Only its small sparks and a brief light rise above it.
- Which spell has which effect is the builder's choice (P7), and the owner played it so. No spell
  stuns, because the sword's heavy attack already leaves enemies helpless. Alternatives: the
  blast stuns briefly instead of slowing, or the bolt slows and the blast poisons. All
  three at once would need a third spell. Only enemies can be slowed so far.
- Simulated fights against three rushers from the 10 places of
  `tests/test_weapon_fights.gd`, starting with full focus. Average health and seconds,
  without avoiding attacks: sword 57 after 4.0 s, bow 78 after 6.9 s, staff alone 86 after
  10.7 s with one fight lost and no focus left, blasts and the sword 76 after 3.8 s, blasts
  and the bow 96 after 5.6 s. So the staff helps the other weapons, and is weak alone. With
  the first numbers (15 and 20 damage, no effects) it beat both alone: 97 after 3.4 s. The
  simulation was a one-off, and the computer aims perfectly.
- `Stamina` became `Reserve`, which holds stamina and focus.
- Tried and rejected: spells that only do damage, see above. Cutting the mouse ray at the
  height of the feet: blasts missed the cursor on higher and lower ground.
