# M-0005: The first enemy fights back

Status: done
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

- Done: accepted by @Jurzo in chat on 2026-12-29. The rusher, the player's defeat,
  and three rushers in the test room, with tests for P1 to P5. R or the
  controller's Back button starts the room over: rushers, health and places.
- The owner played it on 2026-12-29 and answered in chat. On whether three at once
  are fair and every hit was understood (P6): "Three at once is fair for a starter
  fight with only a sword." On whether the look and the feel are worth building on
  (P7): "For basic rusher enemies this is ok".
- Next: the owner approves the merge.
- Choices the mission didn't settle, for the owner to judge: enemies don't hurt
  each other or the dummies; a rusher that notices the player wakes the others
  within 5 m; a rusher never loses interest; it turns after its
  target during the warning; a heavy attack also stops a rusher that isn't
  attacking; the player isn't protected after a hit, so several can land at once;
  defeat shows for 1.5 s; and the rusher's looks and numbers.
- Simulated fights against all three, 12 each from different places: standing
  still loses in about 5 s; light attacks without any defence win with 55 to 85
  health left; stepping away and dodging wins with 85 to 100. The computer aims and
  presses perfectly, so a person will lose more. If it is too easy, more rushers
  or more health are the first things to try.
- Enemies find their way on a map worked out when the room opens
  (`scenes/test_room/walkable.gd`). Its steps in height must stay small: with the
  engine's default, rushers got stuck against the side of the ramp.
- Measured on the owner's computer (RTX 3090) in constant fighting, without a
  frame limit: 0.6 ms per frame on average at 1920×1080 and 2560×1440, and
  under 2.5 ms for 999 frames in 1000. The slowest single frame was 18 ms. 60 frames
  per second need 16.7 ms.
- Tried and rejected: walking straight at the player. Rushers then queued behind
  the first one, so the ones behind step aside. In 243 places where the player
  just stood still, all three got to attack within 8 s in all but 3. Also a flat
  warning area, which the ramp buried; it is now painted on the ground.
