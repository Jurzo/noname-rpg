# M-0007: Concept art for the forest world

Status: in progress
Board: https://github.com/Jurzo/noname-rpg/issues/17

## Goal

The owner can see the world behind the first portal: a forest that is welcoming at
the entrance and wilder farther in. It is the first world players meet, and M2 in
`docs/GDD.md` generates it.

## Not included

- World generation, gathering and fighting.
- Final models, and detailed characters. Enemies are pills.

## Acceptance

- P1: The owner gets three rough versions that clearly differ in colour, light and
  shape, and chooses one. Check: owner's choice in chat, recorded in this mission
- P2: The finished version is shown in three views: the entrance with the
  portal, a place to gather, and a place of interest with enemies, all in the
  game's look and through its camera. Check: screenshots at 1920×1080
- P3: Trees, stone and copper that can be gathered are told apart from scenery at
  a glance. Check: the owner points them out in the screenshots
- P4: The farther view looks more dangerous than the entrance, through colour,
  light and shape alone. Check: the two screenshots side by side
- P5: The player and an enemy stand out among the trees, and a tree doesn't hide
  them for long when the camera turns. Check: screenshot, and a recording of one
  full turn
- P6: The approved colours, shapes and light are written down for later work.
  Check: `docs/features/portals/design.md`
- P7: The owner wants the game to look like this. Check: owner looks at the
  screenshots, and opens the scene and turns the camera

## Plan

Needs M-0003, which is merged. Follow `docs/features/pixelated-look/design.md` and
Direction in `docs/GDD.md`. The owner decided on 2026-12-29 that the art is made
as small scenes in Godot, and that models can be made in Blender if needed. The
scene is static, uses the shared toon material and is seen through the game's own
camera, so that approved art is something the game can show.

Start with Godot's own simple meshes, and use Blender for shapes they can't make.
Export models as `.glb`. Keep the `.blend` sources in a folder with a `.gdignore`
file, because Godot needs Blender installed to import them and CI doesn't have it.

Work in two rounds. First three rough versions that differ in colour, light and
shape, for the owner to choose from or combine. Then finish the chosen one.

The scene goes in `scenes/concepts/forest/`, separate from the game's own
scenes, so it doesn't collide with other missions. Pictures and the recording go
to the owner in the thread. The approved picture and colours go in
`docs/features/portals/design.md`, so later work can follow them.

Project skills to read first: `create-game-assets`, `game-visuals`,
`godot-3d-essentials`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-29. Three rough versions are built
  in `scenes/concepts/forest/`: `forest_pines` (A, a cold pine forest by a stream,
  on a pale morning), `forest_birches` (B, white birches with wide red crowns, in
  autumn) and `forest_giants` (C, giant old trees with pools of sunlight). In each,
  the entrance is on the left and it gets wilder to the right.
- The branch builds on `m-0006-hub-concept-art`, for its `concept_kit.gd`,
  `hub_concept.gd` and `PixelView.zoom_out`, so that must be merged first.
- Next: the owner chooses one or a mix (P1). Then finish it, and delete the others.
- Known problem in C: when the camera turns, a giant trunk can hide a whole fight
  (P5). The game would have to fade such trunks.
- Tried and rejected: green ground and a tan path in C, because it looked like the
  hub. Black enemies in B, because they vanished on the dark ground.
