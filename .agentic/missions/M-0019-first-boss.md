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
- Simulated fights of 8 each, by a computer that avoids 85 % of the warnings and waits 0.5 s
  between attacks, at 1500 health with the poison rule: sword 95 s (6 won), bow 128 s (7),
  staff 591 s (6), mixed 86 s (6). Without the wait: sword 74 s (7), mixed 86 s (5), so for a
  player who never pauses, mixing is not faster than the sword.
- Earlier, without the poison rule: at 600 health 47, 54, 139 and 38 s, so 600 can't give a
  fight of 2 to 4 minutes; at 1500 health 95, 127, 339 and 88 s.
- Next: review by a separate agent, then the owner plays it (P7, P8) and is asked about the
  fight's length, the poison rule, and the merge.
- Tried and rejected: nothing yet.
