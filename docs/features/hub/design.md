# Hub: look

**Status:** idea · **Updated:** 2026-12-29 · [GDD](../../GDD.md)

The player's home is a timber homestead in a meadow, late in the afternoon. On
2026-12-29 the owner chose it from three rough versions: "Let's go with A". The
others were stone ruins at night and white domes on a rock in the sea. The
finished version was approved for merging the same day (M-0006).

This note covers only how the hub looks. How stations and upgrades work isn't
designed yet.

See it: open `scenes/concepts/hub/hub.tscn`, or `hub_early.tscn` for the hub
before anything is built, and press F6. Q and E turn the camera, W A S D moves it,
and Z switches between near and far.

## Shapes

1. Buildings have steep gabled roofs, a dark timber frame, pale walls and a stone
   foot. They are turned a little, so that nothing looks lined up.
2. Each place is told apart by its outline first, then by its colour:

| Place | Outline | Colour |
|---|---|---|
| Portal | Upright ring of rough stones on two round steps | Blue swirl, pale blue runes |
| Smelter | Tall brick bottle with a chimney; ore, a mould and ingots | Orange glow, copper |
| Forge | Straw roof on posts, open hearth, anvil, sword rack | Orange glow, steel |
| Enchanting table | Table with an open book, inside a ring of four posts | Violet cloth, crystals and ring |
| Storage | Lean-to with chests, crates and barrels | Red roof, brown wood |
| Player's home | The biggest house, with a porch and a stone chimney | Red roof, teal shutters |
| NPC's home | A smaller house with washing on a line | Green roof, teal door |

3. Stations stand under open roofs or none, and their working part sticks out in
   front, because the camera looks down from 45 degrees.
4. Magic is the only thing that is blue-green or violet and shines. Fire and lit
   windows are orange and yellow.
5. Early on there is only a straw hut, a chest, a campfire and the portal, whose
   ring stands straight on the ground. The meadow has more trees, stumps and
   boulders where buildings come later.

## Light

| Name | Value |
|---|---|
| Sun | `ffd9a0`, energy 1.0, 44° above the ground, from the front left |
| Light in the shade | `9fb4e0`, energy 0.42 |
| Fire on the ground | `ff9a3d`, reaches about 3.5 m |
| Portal on the ground | `5fd8ff`, reaches 4.5 m |
| Enchanting on the ground | `b070ff`, reaches 3.4 m |

## Colours

Two colours mean a surface with patches of both.

| Surface | Colour |
|---|---|
| Grass | `6fa03c`, `82b246` |
| Paths | `cfa66a`, `bd935a` |
| Timber, dark timber | `7a4a2b`, `50301f` |
| Planks | `9a6238`, `87532f` |
| Walls | `ecd6a8` |
| Red roof | `c4512f`, `a94025` |
| Green roof | `6f8f3a`, `5d7b30` |
| Straw | `e0b04c`, `cb993c` |
| Stone | `a59a8a`, `8f8475` |
| Brick | `b06242`, `95503a` |
| Iron, steel, copper | `4a4b57`, `c3ccd6`, `e58a45` |
| Portal | `1c5fa8`, `35b6d8`, `d8fff4` |
| Magic | `c98bff`, cloth `6a3f8f` |
| Leaves | `4f8a35`, `67a33d`; golden `e0a23a`, `f0bd4c` |

The player's blue (`3d8cd9`) isn't used on the ground or on large surfaces, so
that the player stands out.

## Open questions

- The layout, and what the hub starts with, are placeholders made for the picture.
- The meadow may look too much like the forest world (M-0007). Fences, crops and
  trodden paths are what make this place look lived in; the forest should do
  without them.

## History

- 2026-12-29: three rough versions, one chosen, finished and approved (M-0006).
