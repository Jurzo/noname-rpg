# M-0006: Concept art for the player hub

Status: done
Board: https://github.com/Jurzo/noname-rpg/issues/16

## Goal

The owner can see what the player's home could look like, and choose its mood,
colours and shapes before the hub is built for M2 in `docs/GDD.md`.

## Not included

- A hub that can be played: walking, crafting, upgrades and collisions.
- Final models. Meshes may be reused later, but nothing depends on that.
- The story of the hub, and detailed characters. People are pills.

## Acceptance

- P1: The owner gets three rough versions that clearly differ in colour, light and
  shape, and chooses one. Check: owner's choice in chat, recorded in this mission
- P2: The finished version is shown in three views: the whole hub, the portal,
  and a close view of the stations. All are in the game's look and through its
  camera, which is pulled back for the first because it shows only about 23 × 13
  m. Check: screenshots at 1920×1080
- P3: The portal, a smelter, a forge, an enchanting table, storage and a home for
  an NPC can be told apart without text. Check: the owner names them from the
  screenshots
- P4: One extra picture shows the same hub early on, small and bare, next to the
  upgraded one. Check: screenshots
- P5: The player pill stands out from the ground and the buildings. Check:
  screenshot
- P6: The approved colours, shapes and light are written down for later work.
  Check: `docs/features/hub/design.md`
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

Fixed plots for buildings are still an assumption in the design document. The
picture must not depend on them: if the owner reacts to the layout, record it.

Work in two rounds. First three rough versions that differ in colour, light and
shape, for the owner to choose from or combine. Then finish the chosen one.

The scene goes in `scenes/concepts/hub/`, separate from the game's own scenes,
so it doesn't collide with other missions. Pictures and the recording go to the
owner in the thread. The approved picture and colours go in a new note,
`docs/features/hub/design.md`, so later work can follow them.

Project skills to read first: `create-game-assets`, `game-visuals`,
`godot-3d-essentials`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-29. Three rough versions were shown:
  A, a timber homestead in the late afternoon; B, stone ruins at night; C, white
  domes on a rock in the sea. The owner chose A on 2026-12-29: "Let's go with A"
  (P1). It is finished in `scenes/concepts/hub/` as `hub.tscn` and
  `hub_early.tscn`, with the colours, shapes and light in
  `docs/features/hub/design.md` (P6). The other two were removed; they are in
  commit 3a7a013.
- Asked "If you like the finished hub, may I merge PR 22?", @Jurzo answered on
  2026-12-29: "You may merge 20 and 22". That is taken as approval of the look
  (P7). The owner didn't name the places (P3) or comment on the player (P5).
- Next: nothing here. M2 builds the real hub from `docs/features/hub/design.md`.
- Tried and rejected: thin upright blades of grass, because the outlines turned
  them black. They lie flat instead. Blender wasn't needed.
