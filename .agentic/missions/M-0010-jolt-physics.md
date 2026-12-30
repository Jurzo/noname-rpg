# M-0010: Switch to Jolt physics

Status: done
Board: https://github.com/Jurzo/noname-rpg/issues/27

## Goal

The player never gets stuck on objects, whatever shape they have, and moving, dodging and
fighting feel as before. It comes first because generated worlds bring many more objects.

## Not included

- Changes to movement, combat numbers or the camera.
- New shapes for the objects in the concept scenes.

## Acceptance

- P1: The game runs on Jolt. Check: a test that the project setting is on
- P2: Pushed against many-cornered shapes in random directions, the player always gets
  away again. Check: a new test, which fails with the old physics
- P3: Walking speed, dodge distance, the ramp, walls and what a swing reaches are the same
  as before, within 1 %. Check: the same measurements with both, in the pull request
- P4: Rushers still find their way, and three at once are as hard as before. Check:
  `tests/test_rusher.gd`, and the simulated fights of M-0005 with both
- P5: At 1920×1080 on the owner's computer, a fight against three rushers stays well under
  the 16.7 ms that 60 frames per second need. Check: measured as in M-0005
- P6: Moving, dodging and fighting feel the same. Check: owner plays the test room and
  the forest concept

## Plan

One setting in `project.godot`. Jolt comes with Godot, so it is no new dependency. The
work is in proving that nothing else changed.

M-0007 found the problem: with the old physics the player got stuck for good 5 times in
4,161 pushes, and never with Jolt. If a feeling differs, tune it back to the numbers in
the design notes, not the other way round.

Project skills to read first: `godot-physics`, `physics-tuning`, and
`godot-gdscript-headless-testing` for the tests.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30: "I accept the missions". The setting
  is on, with `tests/test_solid_shapes.gd` for P1 and P2.
- Holding (P2): the forest's shapes from before M-0007 made them simple, and 400
  players, each starting in a free place. The old physics held one for more than a
  second 72 times in 24,000 pushes, and some of them for good. Jolt never did.
- The old physics held players more often the farther the shapes were from the middle
  of the world. The test stands 250 m away, where it fails every time.
- Movement and reach (P3): the same, or within 0.3 %. Characters stop 1 mm from a wall
  instead of touching it.
- Fights (P4): the same results. The numbers for P3 to P5 are in the pull request.
- With Jolt, the tests now and then printed "exceeded the maximum number of jobs", which
  fails the check. They run physics up to 100 times faster than the game and got ahead of
  Godot's worker threads. `run_physics` now lets the threads catch up. After that, the
  warning never came in 4.4 million ticks; before, it took 2,000 to 50,000.
- Godot now uses at most 8 worker threads (P5). With the 32 it takes by itself on the
  owner's computer, frames of 20 to 74 ms came a few times a minute with Jolt. The likely
  reason is that each tick waits for the slowest thread. With 8, the two slowest moments
  in 4 minutes were 19 and 15 ms. With the old physics and 32 threads, 1 of 14 runs
  had such a frame.
- The owner was asked to play the test room and the forest concept, and answered on
  2026-12-30 (P6): "game feels ok after physics change". They approved the merge the
  same day, once a review passes.
- The second review found nothing left to fix.
- Next: nothing here. The bow (M-0016) builds on this.
- Tried and rejected: testing with thorn bushes or roots near the middle of the world.
  They held players too seldom for a test that must fail each time. Also using
  only the thread limit against the warning: it still came in 1 of 109 runs of the tests.
