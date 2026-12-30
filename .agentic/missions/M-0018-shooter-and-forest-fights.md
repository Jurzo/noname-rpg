# M-0018: An enemy that shoots, and fights in the forest

Status: done
Board: https://github.com/Jurzo/noname-rpg/issues/35

## Goal

Fights ask for more than running at the enemy: a shooter keeps its distance while rushers
close in, among trees that give cover. The game leaves the test room for the forest.

## Not included

- A generated forest, the hub and the portal (M-0011, M-0012).
- Brutes and enemy modifiers.

## Acceptance

- P1: A shooter keeps 6 to 10 m from its target, backs off when the player comes close, and
  looks for a place it can shoot from. Check: a new test
- P2: Every shot shows a warning of at least 0.5 s, and can be dodged or blocked by a tree.
  Check: a new test
- P3: A heavy attack interrupts it, as it does a rusher. Check: a new test
- P4: Rushers and shooters are told apart at a glance. Check: screenshot
- P5: The forest has three fights that grow harder with the distance, and whatever looks
  solid is solid. Check: a new test, and owner plays it
- P6: Enemies find their way in the forest and don't get stuck. Check: a new test
- P7: At 1920×1080 on the owner's computer, the hardest fight stays well under 16.7 ms per
  frame. Check: measured as in M-0005
- P8: Mixed fights are fair, and switching weapons helps. Check: owner plays it

## Plan

Needs M-0017. Proposals that the owner accepts with this mission:

- A shooter has 20 health, does 10 damage and shoots every 2 s. Its shot is slow enough to
  step away from: 9 m/s.
- The game starts in the forest. The test room stays, as a scene to open on its own.
- Dying starts the forest over, until there is a hub.

The forest is a fixed one of about 60 × 60 m, built from the approved concept
(`scenes/concepts/forest/`) and `docs/features/portals/design.md`. M-0011 puts the
portal in it. Move what rushers and shooters share, such as noticing and finding the way,
into one place.

Project skills to read first: `game-ai`, `level-design`, `godot-3d-essentials`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30. The shooter (`scenes/shooter/`), the
  forest (`scenes/forest/`) and three fights (`scenes/main.tscn`) are built, with tests in
  `tests/test_shooter.gd` (P1 to P3) and `tests/test_forest.gd` (P5, P6). What enemies share
  is in `scenes/enemies/`. The test room's fight is `scenes/test_room/room_fight.tscn`.
- The owner played it on 2026-12-30 and said about P8: "The ranged enemies felt like a good
  motivator for switching to ranged. And occasional magic use helps with clearing melee
  enemies".
- The owner approved the merge in chat on 2026-12-30, once the reviewer's last check passes.
- Next: nothing. M-0019 brings the first boss.
- Choices the mission didn't settle, for the owner to judge: a shooter is a slim coral pill
  with a dark pointed hat and an ember that grows while it warns. A red lane shows where the
  shot will go. It warns for 0.7 s, walks at 3.5 m/s, stays within 6 to 9 m instead of 10, so
  that it is in the picture, and its shot flies 13 m. The fights hold 2 rushers and 1
  shooter, 3 and 2, and 4 and 3. Health doesn't come back between them.
- The review of f2d551a found that a shooter in a narrow way closed it for the rushers behind
  it. Now an enemy that gets nowhere for a second walks through a shooter, so for a moment
  the two overlap. Without a good place to shoot from, a shooter shoots from closer by.
- Solid things are now only as high as they look, up to 4 m, so that shots pass over low
  ones. Before, the concept's were all higher.
- Hidden weaknesses, freezing and immunity to poison, which the owner suggested on
  2026-12-30, are written down in `docs/features/enemies/design.md` and not built.
- Measured on the owner's computer (RTX 3090) in constant fighting with all 15 enemies in
  the scene and the third fight awake, without a frame limit: 1.1 ms per frame on average
  at 1920x1080 and under 2 ms for 999 frames in 1000, in three one-minute runs that
  alternated with the test room (0.56 ms). The slowest single frame was 27 ms, once in
  160,000. Of six earlier runs in a window, one was slow (6.2 ms on average, one frame of
  505 ms), and the window had another size in the runs after it. The cause isn't known; the
  others were like the three. Fading what hides the player took 9 ms at first, because it
  looked at every tree each frame. Now it skips those that aren't between the player and
  the camera. The forest opens in 0.6 s.
- Simulated fights, each from full health, with a computer that dodges half of the warnings,
  6 per fight and weapon. Average health left after the first, second and third fight:
  sword 70, 65, 40; bow 100, 80, 76; staff, and the sword without focus, 90, 77, 51 with one
  lost; sword and bow mixed 87, 58, 60. So the fights grow harder, but the bow alone does
  better than switching. The computer aims perfectly, so the owner's play decides (P8).
- Tried and rejected: giants south of a clearing, whose trunks hid the fight. A shooter that
  stops 0.4 m from its place: it could stand there for ever with a mushroom in the way.
