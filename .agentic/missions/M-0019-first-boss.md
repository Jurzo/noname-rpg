# M-0019: The first boss

Status: in progress
Board: https://github.com/Jurzo/noname-rpg/issues/36

## Goal

At the far end of the forest waits a colossus that rewards using all three weapons. This
completes M2: the owner decides whether the fighting carries the game.

## Not included

- Other bosses, and modifiers on bosses.
- What it drops, until there are materials (M-0013).

## Acceptance

- P1: The colossus has 600 health and three attacks, each with a warning of at least
  0.7 s. Check: a new test
- P2: After its big attacks, weak spots open for a few seconds. Check: a new test
- P3: Heavy melee attacks on the body and full bow draws on open weak spots do 150 %
  damage, and light hits and quick draws on the armour 75 %. Everything else does 100 %.
  Check: a new test
- P4: Below half health it fights differently. Check: a new test
- P5: It returns to full health when the player dies or leaves the fight, and stays gone
  once defeated until the forest starts over. Check: a new test
- P6: Simulated fights with each weapon alone can be won, and mixing them is faster. Check:
  the results in the pull request
- P7: The fight takes 2 to 4 minutes, every hit taken can be understood, and switching
  weapons is worth it. Check: owner plays it
- P8: The fighting is worth building on. Check: the owner's answer after playing, recorded
  in this mission

## Plan

Needs M-0018. The rules are in `docs/features/enemies/design.md`. Proposals that the
owner accepts with this mission:

- The colossus is the forest's boss: a giant of old wood and stone, 4 m tall, with
  pink light in its cracks where it is weak.
- Its attacks: a slam in front of it, a sweep around it, and a throw at a player who
  stays far away.
- Below half health it calls two rushers once, which is where magic helps.
- Its health shows in a long bar at the bottom of the screen during the fight.

Look first: show the owner two or three rough shapes before finishing one.

Project skills to read first: `game-ai`, `game-feel`, `game-visuals`,
`create-game-assets`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30. The fight is built in
  `scenes/colossus/`: three attacks, weak spots, damage by
  tool, two helpers below half health, and the health bar. It waits in a clearing in the
  northeast corner of the forest. The rules for armour and weak spots are in
  `scenes/combat/armoured_hurtbox.gd` and `weak_spot.gd`. Tests: `tests/test_colossus.gd`.
- Its health is 1500 instead of P1's 600 in the version that the owner plays. That is an
  agent's pick, not the owner's: ask about the length of the fight then.
- The look: @Jurzo picked "option C" on 2026-12-30, the antlers, from three rough shapes.
- Poison gets in only when a bolt hits the open heart. That too is an agent's pick: the owner
  was asked and hasn't answered. `keeps_poison_out` in `colossus.tscn` turns it off.
- The first review found a ring around the boss in which it hardly attacked. It now goes up to
  7.5 m from its place, and throws when it hasn't got close enough to strike for 3.5 s.
  Simulated results from before that let the bow and the staff win from inside the ring, so
  they don't count.
- Simulated fights of 8 each since then, by a computer that waits 0.5 s between attacks. At
  1500 health, avoiding 85 % of the warnings: sword 95 s (5 won), bow 116 s (4), staff none
  won, mixed 86 s (6). Avoiding 95 %: sword 98 s (7), bow 118 s (5), staff none, mixed 87 s (8).
  At 600 health, avoiding 85 %: sword 40 s (8), bow 53 s (7), staff 199 s (2), mixed 37 s (8).
- So P6 isn't met at 1500 health: the staff alone is too slow. Letting poison in at 1500 gave
  it 1 win of 8 while avoiding 95 %, and at 600 it gave 5 of 8 while avoiding 85 %.
- Without the wait, at 1500 and 85 %: sword 73 s (7), mixed 86 s (5), so for a player who never
  pauses, mixing is not faster than the sword.
- Next: review by a separate agent, then the owner plays it (P7, P8) and is asked about the
  fight's length, the poison rule, and the merge.
- Tried and rejected: nothing yet.
