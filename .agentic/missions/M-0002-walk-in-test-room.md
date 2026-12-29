# M-0002: Walk around a test room

Status: done
Board: https://github.com/Jurzo/noname-rpg/issues/5

## Goal

The owner can move a pill-shaped character around a test room, seen through the
high angled camera, and judge whether moving and looking around feel right. It is
the first of four missions for M1 in `docs/GDD.md`, and the others build on it.

## Not included

- The pixelated cel-shaded look (M-0003), and fighting (M-0004, M-0005).
- Menus, sound and saving.

## Acceptance

- P1: The character moves in any direction relative to the camera, at the same
  speed diagonally as straight. Check: `tests/test_player_movement.gd`
- P2: It is stopped by walls and never leaves the room or falls through the
  floor. Check: `tests/test_player_movement.gd`
- P3: It faces the aim point, from the mouse or the right stick, and its facing
  can be seen. Check: `tests/test_player_aim.gd`, and a screenshot
- P4: The camera follows the character equally fast at 30 and 144 frames per
  second, turns in equal steps, and a full turn returns to the start. Check:
  `tests/test_camera.gd`
- P5: Everything works with keyboard and mouse, and with a controller. Check:
  `tests/test_input_map.gd` for the bindings, and the owner plays it
- P6: Moving and turning the camera feel right. Check: owner plays it

## Plan

A room about 20 × 20 m with walls, a few solid objects to walk around, and a
ramp. The player is its own scene, and the camera follows a target it is given,
so neither assumes there is only one player (D-0004). Movement and aim maths sit
in plain scripts that tests can call.

Starting points to adjust in play: speed 5 m/s, orthographic camera 45° above the
floor, turning in 45° steps with Q and E or the shoulder buttons. When the owner
is happy, the values go in a design note for camera and controls.

Project skills to read first: `camera-systems`, `input-systems`, `godot-physics`, and `godot-gdscript-headless-testing` for
the tests.

## State

- Done: the room, character, camera, controls and tests for P1 to P5. Built on
  the branch `claude/project-thread-82tjwm`, the only one the cloud session could push to.
- Next: the owner plays it (P5, P6) and approves the merge. When the values feel
  right, write them in a design note for camera and controls.
- For the owner to judge, because the mission didn't settle it: with a controller
  and the right stick let go, the character faces where it walks.
- Tried and rejected: the common camera smoothing `lerp(target, 1 - exp(-rate * dt))`,
  because it trails a walking character less at 30 than at 144 frames per second.
