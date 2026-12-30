# M-0019: The first boss

Status: done
Board: https://github.com/Jurzo/noname-rpg/issues/36

## Goal

At the far end of the forest waits a colossus that rewards using all three weapons. This
completes M2: the owner decides whether the fighting carries the game.

## Not included

- Other bosses, and modifiers on bosses.
- What it drops, until there are materials (M-0013).

## Acceptance

- P1: The colossus has 800 health, a slam, a sweep and a throw, and each attack has a warning
  of at least 0.7 s. Check: a new test
- P2: After several attacks in a row it kneels: its weak spot opens for a few seconds, the
  ground around it burns at first, and it heals unless it is poisoned. Check: a new test
- P3: Heavy melee attacks on the body and full bow draws on open weak spots do 150 %
  damage, and light hits and quick draws on the armour 75 %. Everything else does 100 %.
  Check: a new test
- P4: Below half health it attacks more times in a row and calls two rushers, and below
  a quarter a rusher and a shooter. While they fight, it only throws small stones with marked
  circles. Check: a new test
- P5: It returns to full health when the player dies or leaves the fight, and stays gone
  once defeated until the forest starts over. Check: a new test
- P6: Simulated fights with mixed weapons can be won, and are clearly faster than with one
  weapon. Check: the results in the pull request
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
- @Jurzo asked for changes to the first version on 2026-12-30, which P1, P2, P4 and P6 now say: "I
  think the boss fight can be made slightly faster. [...] The boss should do a larger barrage
  of attacks before revealing it´s weak point. It could also encourage the player to stay away
  by spawning a damaging AoE spell under itself while it recovers. The poison would prevent the
  recovery. The boss should change attack style while it's minions are in play. It could start
  throwing something or casting small indicated AoE spells". Asked whether "recovers" means that
  it heals: "yes". P6 follows D-0011.
- The second call for helpers. @Jurzo on 2026-12-30: "The fight feels a lot better now. Maybe there
  could even be 2 mob phases and the second one would even add a caster enemy in the mix. Or
  would that be too demanding of the first boss?" After
  trying it: "It's not too hard, let's keep it". In simulated fights with mixed weapons and a
  wait of 0.5 s, avoiding 97 % of the warnings, it takes the wins from 8 to 5 of 8, the time
  from 69 to 80 s, and the health left after a win from 68 to 46. Avoiding 90 %: from 5 to 4
  wins, 67 to 76 s, and 46 to 30 health.
- Its health of 800 and the other numbers are an agent's picks, for the owner to judge.
- The look: @Jurzo picked "option C" on 2026-12-30, the antlers, from three rough shapes.
- Simulated fights of 8 each, by a computer that waits 0.5 s between attacks. Avoiding 90 % of
  the warnings: sword 172 s (1 won), bow 155 s (1), staff 181 s (1), mixed 69 s (5). Avoiding
  97 %: sword 175 s (5), mixed 70 s (8). Without the wait and avoiding 97 %: sword 129 s (7),
  mixed 41 s (8). How often the bow and the staff win depends on how the computer moves at the
  edge of the clearing: another way of moving gave them 7 wins of 8, in about the same time.
- The first review found a ring around the boss in which it hardly attacked. It now throws
  when it hasn't got close enough to strike for 2 s.
- The owner played it on 2026-12-30: "The fight feels a lot better now", and "You may merge when
  review passes". The last review found nothing that must be fixed. The owner didn't answer P7's
  2 to 4 minutes or P8 in so many words.
- Next: nothing. The owner asked to stop work after this merge.
- Tried and rejected: opening the heart after every slam and sweep, and poison only through
  the heart (it left the staff too weak alone).
