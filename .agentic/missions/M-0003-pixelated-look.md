# M-0003: Pixelated cel-shaded look

Status: accepted
Board: https://github.com/Jurzo/noname-rpg/issues/6

## Goal

The test room shows the art style the game aims for, so the owner can judge it
early, in motion, before other art is made. This is the biggest open risk named in
`docs/GDD.md`.

## Not included

- Detailed models, textures, particles and weather.
- A settings menu for graphics.

## Acceptance

- P1: The game is drawn at a low resolution and scaled up in whole steps, so all
  pixels have the same size at 1920×1080 and 2560×1440. Check: screenshots at both
  sizes
- P2: Light falls in clear steps on characters and objects. Check: screenshot
- P3: Characters and objects have an outline that sets them apart from the floor.
  Check: screenshot
- P4: Still objects don't shimmer while the camera follows the player. Check:
  recording of a slow walk, and the owner plays it
- P5: It holds 60 frames per second in the test room on the owner's computer.
  Check: the frame time shown in the room, read by the owner
- P6: The look is worth building the game on. Check: owner plays it

## Plan

Needs M-0002. Start from the values under Direction in `docs/GDD.md`. The camera
moves in whole low-resolution pixels to avoid shimmer, and the leftover is
corrected when the picture is scaled up. Light steps are in one shared material,
so every later object gets the look by using it.

Open: aiming must still be exact although the picture is low resolution. Text and
menus are drawn at full resolution unless the owner prefers pixelated text.

Project skills to read first: `godot-shaders`, `shader-programming`, `camera-systems`, and `godot-gdscript-headless-testing` for
the tests.

## State

- Done: accepted by @Jurzo in chat on 2026-12-29. Nothing is built yet.
- Next: build it once M-0002 is merged.
- Tried and rejected: nothing.
