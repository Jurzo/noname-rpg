# M-0004: Melee attacks and dodge

Status: done
Board: https://github.com/Jurzo/noname-rpg/issues/7

## Goal

The player can strike training dummies and dodge, so the owner can judge the feel
of melee before an enemy strikes back.

## Not included

- Enemies that move or attack (M-0005).
- Ranged and magic weapons, armour, items and skills.

## Acceptance

- P1: Light and heavy attacks, stamina and dodge follow the rules and numbers in
  `docs/features/combat/design.md`. Check: `tests/test_melee.gd`,
  `tests/test_stamina.gd`
- P2: One swing hits each target at most once, and hits several targets in reach.
  Check: `tests/test_melee.gd`
- P3: An attack that lands during the untouchable part of a dodge does no damage,
  and one that lands after it does. Check: `tests/test_dodge.gd`
- P4: A dodge pressed during an attack starts when the attack's hit is over.
  Check: `tests/test_dodge.gd`
- P5: Health and stamina are visible, and a hit is clearly noticeable. Check:
  recording, and the owner plays it
- P6: Attacking and dodging feel good. Check: owner plays it

## Plan

Needs M-0002. Health, stamina and damage are plain scripts used by players and
enemies alike. The numbers live in one data file per weapon, so they can be tuned
without touching code. Pills have no limbs, so the weapon's own movement shows the
attack.

If playing changes a number, the design note changes in the same pull request.

Project skills to read first: `game-feel`, `input-systems`, `rpg`, and `godot-gdscript-headless-testing` for
the tests.

## State

- Done: accepted by @Jurzo in chat on 2026-12-29. Attacks, stamina, dodge, four
  training dummies, and bars for health and stamina, with tests for P1 to P4.
- The owner played it on 2026-12-29 and accepted it in chat (P5, P6): "PR 15
  playtest is ok".
- The owner approved the merge in chat on 2026-12-29.
- Next: nothing. M-0005 builds on it.
- For M-0005: `Hurtbox` holds health and is what attacks hit, `Melee.targets`
  finds what a swing reaches, and `AttackData` holds an attack's numbers, all in
  `scenes/combat/`. `Hurtbox.was_hit` passes on the attack, for the rule that
  heavy attacks interrupt; a dummy has nothing to interrupt. Any attacker can
  hit any hurtbox except its own, so rushers would hit each other.
- Choices the mission didn't settle, in the version the owner played: a dodge goes
  backwards when standing still and stops dead at its end; a swing goes from
  right to left and hits targets in that order; stamina doesn't refill during a dodge or heavy
  attack, so that four dodges in a row empty it; an attack slows the walk; the
  body turns bright while it is untouchable; the buttons; and all timings that
  were not in the design note before.
- Measured on the owner's computer (RTX 3090) in constant fighting, without a
  frame limit: 0.5 ms per frame on average and 1.3 ms at worst, at 1920×1080 and
  2560×1440. 60 frames per second need 16.7 ms.
- Tried and rejected: slowing the whole game for a moment when a hit lands. It
  would stop every player in co-op (D-0004), so only the attacker pauses.
