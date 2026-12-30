# Pixelated cel-shaded look

**Status:** implemented · **Updated:** 2026-12-29 · [GDD](../../GDD.md)

The world is drawn as a small picture and scaled up, with light in clear steps
and dark outlines. Built in M-0003. The owner played it on 2026-12-29 and
accepted it: "Looks ok and can merge."

## Rules

1. Every pixel of the picture is the same whole number of screen pixels wide.
   Text is drawn at full resolution.
2. The picture fills the window. A window that isn't a multiple of 640×360 shows
   more or less of the world, for example 17% less height at 1600×900.
3. Still objects keep their pixels while the camera moves. A few single pixels on
   edges can still change.
4. Light falls in three steps. Every material in the world uses `toon.gdshader`,
   or includes `toon_light.gdshaderinc` in its own shader.
5. Outlines are drawn from shape, not per object, so new objects get them by
   themselves. Low drops and gentle folds, like the foot of the ramp, get none.
6. Where something is in front of a player's character, a bright line goes around the
   hidden part, body and weapon, so that it can always be found. It shows behind
   everything: enemies, which stay solid, scenery, and scenery that has faded. The
   owner on 2026-12-30: "The outline should always show even if the foreground is
   faded". A defeated character has no such line. (M-0009)
7. Aiming uses the smooth camera (`CameraRig.camera`), which matches what is on
   screen. The camera that draws moves in whole pixels.

## Numbers

| Name | Value | Unit | Where it is set |
|---|---|---|---|
| Picture | 640×360 | pixels; 3 times at 1920×1080, 4 times at 2560×1440 | `pixel_grid.gd` |
| World per pixel | 13 / 360 | m | `pixel_grid.gd` |
| Middle light step from | 0.3 | of light falling straight on | `toon_light.gdshaderinc` |
| Brightest light step from | 0.6 | of light falling straight on | `toon_light.gdshaderinc` |
| Outline | 1 | pixel | `outline.gdshader` |
| Line around a hidden character | 1 | pixel, colour `a6f2ff` | `hidden_outline.gdshader` |
| How far in front something must be to hide it | 0.1 | m | `hidden_outline.gdshader` |
| Smallest drop with an outline | 0.25 | m | `outline.gdshader` |
| Sharpest fold without an outline | about 41 | degrees | `outline.gdshader` |

## Open questions

- A character can tremble by up to half a pixel while it runs, because it is drawn
  on whole pixels while the view glides. The owner was told and accepted the look.
  The other way is a steady character and a world that moves in small steps.

## History

- 2026-12-29: built and accepted (M-0003).
- 2026-12-30: line around a hidden character added (M-0009).
