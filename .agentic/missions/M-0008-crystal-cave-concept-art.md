# M-0008: Concept art for the crystal cave world

Status: done
Board: https://github.com/Jurzo/noname-rpg/issues/18

## Goal

The owner can see a world that is clearly different from the forest: a dark cave
lit by crystals. Together, the two show whether the portal's ingredients can give
worlds with their own character.

## Not included

- World generation, gathering and fighting.
- Final models, and detailed characters. Enemies are pills.
- The third biome, ruins.

## Acceptance

- P1: The owner gets three rough versions that clearly differ in colour, light and
  shape, and chooses one. Check: owner's choice in chat, recorded in this mission
- P2: The finished version is shown in three views: the entrance with the
  portal, a crystal chamber, and a boss's place, all in the game's look and
  through its camera. Check: screenshots at 1920×1080
- P3: Iron and crystal that can be gathered are told apart from scenery at a
  glance. Check: the owner points them out in the screenshots
- P4: Beside the forest pictures, or the game's test room if those aren't done,
  it is plainly another world. Check: the pictures side by side
- P5: The player, an enemy and the floor's edge can be read in the darkest part.
  Check: screenshot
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

Open: the camera looks down from above, so the cave has no visible ceiling. The
rough versions should try how to show that it is underground. The light has three
steps, so a dark place must be tried early.

Work in two rounds. First three rough versions that differ in colour, light and
shape, for the owner to choose from or combine. Then finish the chosen one.

The scene goes in `scenes/concepts/crystal-cave/`, separate from the game's own
scenes, so it doesn't collide with other missions. Pictures and the recording go
to the owner in the thread. The approved picture and colours go in
`docs/features/portals/design.md`, so later work can follow them.

Project skills to read first: `create-game-assets`, `game-visuals`,
`godot-3d-essentials`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-29. Three rough versions were shown:
  A, a violet geode; B, a flooded cave of pale dripstone; C, basalt columns over a
  drop, lit by amber crystals. The owner chose A on 2026-12-29: "Cave A" (P1). It is
  built in `scenes/concepts/crystal-cave/cave.tscn`, with the colours, shapes and
  light in `docs/features/portals/design.md` (P6). The other two were removed; they
  are in commit 0692355.
- Also done: the player walks through the whole cave, and rock, pillars and
  crystals fade while they hide the player, with M-0007's `SeeThrough`. Everything
  that looks solid stops the player, after the owner found things to walk through in
  the forest. The line in the forest's shadows isn't in the cave.
- The owner's look on 2026-12-30: "The gatherable crystals and ores in the caves
  could be located on the walls so that they are less likely to obstruct the
  players movement in narrow passageways. The iron ore could be colored to be more
  accurate to actual iron ore. Otherwise it looks ok." Both are done.
- The first agent review found that the player could get stuck between crystals, and
  that the portal and the boss didn't fade. The portal now does. Enemies and the boss
  don't, because the owner said on 2026-12-30: "Enemies should stay solid".
- The pull request is 24. M-0006 and M-0007, which it builds on, are merged.
- The second and third agent reviews found nothing that must be fixed.
- The owner approved on 2026-12-30: "ore and crystals are ok and 24 can be merged"
  (P3, P7).
- Next: nothing here. M2 builds the real cave from
  `docs/features/portals/design.md`. A highlighted outline for a hidden player is a
  mission of its own.
- Tried and rejected: a bright B, because it looked like a meadow. A blue floor in
  A, because the player stood out less. Blender wasn't needed.
  Convex collision shapes with many corners, because Godot's physics now and then
  holds the player at them for good. Boxes and cylinders don't.
