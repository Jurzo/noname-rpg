# M-0005: The first enemy fights back

Status: accepted
Board: https://github.com/Jurzo/noname-rpg/issues/8

## Goal

The player can win or lose a fight against rushers. This completes M1: the owner
decides whether the look and the feel are worth building on.

## Not included

- Shooters, brutes, modifiers and bosses.
- Loot and experience.
- Waking in the hub after dying. Until there is a hub, the room restarts.

## Acceptance

- P1: A rusher notices a player nearby, runs to them around obstacles, and
  attacks in reach. Check: `tests/test_rusher.gd`
- P2: Every attack shows its warning for at least the time set in
  `docs/features/combat/design.md`. Check: `tests/test_rusher.gd`
- P3: A heavy attack interrupts a rusher's attack. Check: `tests/test_rusher.gd`
- P4: The enemy picks its target from a list of players, also when there are two.
  Check: `tests/test_rusher.gd`
- P5: At zero health an enemy disappears, and the player's defeat restarts the
  room. Check: `tests/test_defeat.gd`
- P6: Three rushers at once are a fair fight, and every hit taken can be
  understood. Check: owner plays it
- P7: The look and the feel are worth building on. Check: the owner's answer after
  playing, recorded in this mission

## Plan

Needs M-0003 and M-0004. Three simple states: wait, chase, attack. Damage goes
through the same scripts as the player's. The room gets a key that brings the
rushers back, so a fight can be repeated quickly.

Project skills to read first: `game-ai`, `game-feel`, and `godot-gdscript-headless-testing` for
the tests.

## State

- Done: accepted by @Jurzo in chat on 2026-12-29. Nothing is built yet.
- Next: build it once M-0003 and M-0004 are merged.
- Tried and rejected: nothing.
