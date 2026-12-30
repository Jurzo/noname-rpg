# M-0010: Switch to Jolt physics

Status: draft
Board: https://github.com/Jurzo/noname-rpg/issues/27

## Goal

The player never gets stuck on objects, whatever shape they have, and moving, dodging and
fighting feel as before. It comes first because generated worlds bring many more objects.

## Not included

- Changes to movement, combat numbers or the camera.
- New shapes for the objects in the concept scenes.

## Acceptance

- P1: The game runs on Jolt. Check: a test that the project setting is on
- P2: Pushed against many-cornered shapes in random directions, the player always gets
  away again. Check: a new test, which fails with the old physics
- P3: Walking speed, dodge distance, the ramp, walls and what a swing reaches are the same
  as before, within 1 %. Check: the same measurements with both, in the pull request
- P4: Rushers still find their way, and three at once are as hard as before. Check:
  `tests/test_rusher.gd`, and the simulated fights of M-0005 with both
- P5: At 1920×1080 on the owner's computer, a fight against three rushers stays well under
  the 16.7 ms that 60 frames per second need. Check: measured as in M-0005
- P6: Moving, dodging and fighting feel the same. Check: owner plays the test room and
  the forest concept

## Plan

One setting in `project.godot`. Jolt comes with Godot, so it is no new dependency. The
work is in proving that nothing else changed.

M-0007 found the problem: with the old physics the player got stuck for good 5 times in
4,161 pushes, and never with Jolt. If a feeling differs, tune it back to the numbers in
the design notes, not the other way round.

Project skills to read first: `godot-physics`, `physics-tuning`, and
`godot-gdscript-headless-testing` for the tests.

## State

- Done: tried on 2026-12-30 while drafting. With only the setting changed,
  `python tools/check.py` passes. Nothing was measured or played.
- Next: the owner accepts the mission.
- Tried and rejected: nothing yet.
