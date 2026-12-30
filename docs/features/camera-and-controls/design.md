# Camera and controls

**Status:** implemented · **Updated:** 2026-12-30 · [GDD](../../GDD.md)

The player sees the character from a high angle and turns the view in steps, so
the picture stays steady and crowds stay readable (D-0001). Built in M-0002. The
owner played it on 2026-12-29 and accepted it: "Looks ok. Character direction
with controller ok."

## Rules

1. Movement follows the screen: up walks away from the camera, whichever way it
   is turned. Diagonal movement isn't faster.
2. With the mouse, the character faces the cursor. With a controller, it faces
   where the right stick points, and where it walks when the stick is let go.
   With the bow or the staff and a mouse, the character faces the enemy under the cursor, also when
   the cursor is on its head or it stands higher or lower.
3. The device used last decides the aim, without a setting.
4. The camera turns in equal steps. Quick presses add up.
5. The camera follows equally fast at any frame rate.
6. Whatever hides the character from the camera fades while it is in the way. The
   owner asked for it on 2026-12-29: "the objects obstructing view of the player
   should fade slightly", and on 2026-12-30: "The fade strength level is ok". An object fades as a whole and loses its outline
   meanwhile. It is an object that is in the group `can_hide`, in a scene with a
   `SeeThrough` node. So far those are the forest
   (M-0018) and the concepts of the forest and the crystal cave (M-0007, M-0008). Enemies never fade, as the owner
   decided on 2026-12-30: "Enemies should stay solid".

| | Keyboard and mouse | Controller |
|---|---|---|
| Move | W A S D | Left stick |
| Aim | Mouse | Right stick |
| Turn the camera | Q, E | Shoulder buttons |
| Light attack | Left mouse button | Right trigger |
| Heavy attack | Right mouse button | Left trigger |
| Draw and shoot the bow | Hold and let go of the left mouse button | Hold and let go of the right trigger |
| Bolt | Left mouse button | Right trigger |
| Blast | Right mouse button | Left trigger |
| Pick the sword, the bow or the staff | 1, 2, 3 | |
| Next weapon | Mouse wheel, either way | Y |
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
| Fade of what is in the way | 65 | % see-through | `see_through.gd` |
| Time to fade | 0.2 | s | `see_through.gd` |
| Stick dead zone | 0.2 | of full tilt | `project.godot` |

Trees taller than about 20 m reach above the camera, which then cuts through them. A scene
with such trees moves the camera back with `back` on its `CameraRig`, 34 m in the forest.
That also makes the camera see farther, or shadows get paler near the top of the picture.

## Open questions

- Should things that hide an enemy fade too? Now only what hides the player does.

## History

- 2026-12-29: built and accepted (M-0002).
- 2026-12-29: attack and dodge buttons added (M-0004).
- 2026-12-29: things in the way fade (M-0007).
- 2026-12-30: buttons for the bow and for switching weapons (M-0016).
- 2026-12-30: buttons for magic (M-0017).
- 2026-12-30: things in the way fade in the game too, and the camera can stand farther back
  (M-0018).
