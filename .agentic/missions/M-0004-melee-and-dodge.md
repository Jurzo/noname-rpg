# M-0004: Melee attacks and dodge

Status: accepted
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

- Done: accepted by @Jurzo in chat on 2026-12-29. Nothing is built yet.
- Next: build it once M-0002 is merged.
- Tried and rejected: nothing.
