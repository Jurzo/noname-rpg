# Camera and controls

**Status:** implemented · **Updated:** 2026-12-29 · [GDD](../../GDD.md)

The player sees the character from a high angle and turns the view in steps, so
the picture stays steady and crowds stay readable (D-0001). Built in M-0002. The
owner played it on 2026-12-29 and accepted it: "Looks ok. Character direction
with controller ok."

## Rules

1. Movement follows the screen: up walks away from the camera, whichever way it
   is turned. Diagonal movement isn't faster.
2. With the mouse, the character faces the cursor. With a controller, it faces
   where the right stick points, and where it walks when the stick is let go.
3. The device used last decides the aim, without a setting.
4. The camera turns in equal steps. Quick presses add up.
5. The camera follows equally fast at any frame rate.

| | Keyboard and mouse | Controller |
|---|---|---|
| Move | W A S D | Left stick |
| Aim | Mouse | Right stick |
| Turn the camera | Q, E | Shoulder buttons |
| Light attack | Left mouse button | Right trigger |
| Heavy attack | Right mouse button | Left trigger |
| Dodge | Space | A |

Attacks are on the triggers so that the right thumb can keep aiming.

## Numbers

| Name | Value | Unit | Where it is set |
|---|---|---|---|
| Walking speed | 5 | m/s | `player.gd` |
| Speeding up and stopping | 50 | m/s² | `player.gd` |
| Camera angle | 45 | degrees above the floor | `camera_rig.tscn` |
| Camera view, orthographic | 13 | m from top to bottom of the screen; differs in some [window sizes](../pixelated-look/design.md) | `pixel_grid.gd` |
| One turn | 45 | degrees | `camera_rig.gd` |
| Follow rate | 10 | per second; trails a walking character by 0.5 m | `camera_rig.gd` |
| Turn rate | 12 | per second; most of a turn takes 0.2 s | `camera_rig.gd` |
| Stick dead zone | 0.2 | of full tilt | `project.godot` |

## Open questions

- Tall objects can hide the character. Turning the camera helps; is it enough
  in a generated world?

## History

- 2026-12-29: built and accepted (M-0002).
- 2026-12-29: attack and dodge buttons added (M-0004).
