# M-0012: A new forest from every portal

Status: draft
Board: https://github.com/Jurzo/noname-rpg/issues/29

## Goal

Closing the first portal and opening it again leads to a forest nobody has seen before,
worth exploring and more dangerous farther in.

## Not included

- Choosing ingredients, other biomes, bosses, people to rescue and new enemies.
- Gathering (M-0013). Trees, stone and copper stand in the world but can't be taken yet.

## Acceptance

- P1: The same seed gives the same world, and different seeds give different ones. Check:
  a new test
- P2: In 200 worlds, every place of interest and enough wood, stone and copper for all of
  M-0014 can be reached from the entrance. Check: a new test, with fewer worlds if
  200 take more than a minute, and all 200 once in the pull request
- P3: No enemy starts within 20 m of the entrance, and groups grow with the distance.
  Check: the same test
- P4: The player can close the portal, is told what is lost and asked first, and can open
  it again for free. Check: a new test
- P5: A world opens within 3 seconds, and stays well under 16.7 ms per frame at 1920×1080
  on the owner's computer. Check: measured
- P6: Three worlds look like the approved forest. Check: screenshots, and the owner's
  answer
- P7: Exploring is fun: little empty walking, and it is clear where danger grows. Check:
  owner plays at least two worlds

## Plan

Needs M-0011 and an answer to D-0006. Rules 9 to 12 and the numbers are in
`docs/features/portals/design.md`: 200 × 200 m and 5 to 8 places of interest. This
milestone uses rushers alone, in groups of 1 to 5. A place of interest is a group of enemies
around richer resources.

The generator is a plain script that returns a list of what stands where. A separate part
builds the scene from it. So worlds can be tested without a picture, and saved (D-0008).

Project skills to read first: `procedural-gen`, `level-design`,
`performance-optimization`.

## State

- Done: nothing yet.
- Next: the owner answers D-0006 and accepts the mission.
- Tried and rejected: nothing yet.
