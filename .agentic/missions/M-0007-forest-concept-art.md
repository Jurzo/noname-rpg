# M-0007: Concept art for the forest world

Status: done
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

- Done: accepted by @Jurzo in chat on 2026-12-29. Three rough versions were shown:
  A, cold pines by a stream; B, red birches in autumn; C, giant old trees. The owner
  chose C on 2026-12-29: "C, the objects obstructing view of the player should fade
  slightly" (P1). It is finished in `scenes/concepts/forest/`, with the colours,
  shapes and light in `docs/features/portals/design.md` (P6). The other two were
  removed; they are in commit 6c018e0.
- The fade the owner asked for is `scenes/camera/see_through.gd`, tested in
  `tests/test_see_through.gd`. The player can walk in the scene, to try it.
- The owner walked in the scene on 2026-12-30: "The fade strength level is ok". Two
  things were wrong and are fixed. Shadows got paler above a line near the top,
  because they faded out near the end of the camera's reach. The log and other
  solid-looking objects could be walked through. `tests/test_forest_concept.gd`
  covers both.
- The owner approved the look on 2026-12-30, after walking in the scene and getting
  the new pictures: "Forest looks great" (P7).
- The first review found that the player stuck to solid things. With one many-cornered
  shape for each object, the player got stuck for good 5 times in 4,161 pushes in
  random directions. With boxes and cylinders it was 0 in 4,320. It was also 0 with
  the same many-cornered shapes in Jolt, Godot's newer physics engine, which the
  project doesn't use. That is worth a mission before worlds are generated.
- Asked on 2026-12-30 whether the forest may be merged once its review passes,
  @Jurzo answered: "yes". The second review passed. The owner was asked what looks
  gatherable but didn't say (P3), and didn't comment on P4 or on the enemies (P5).
- Next: nothing here. M2 builds the real forest from
  `docs/features/portals/design.md`.
- Tried and rejected: green ground and a tan path, because it looked like the hub.
  Small glints on what can be gathered and specks of light in the air, because the
  outlines turned them black. Fading per pixel in the shared shader, because
  see-through materials get no outlines. Blender wasn't needed.
