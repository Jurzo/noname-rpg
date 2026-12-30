# noname-rpg: Game Design Document

**Version:** 0.7 · **Updated:** 2026-12-30 · [Features](#feature-index) · [Decisions](#decisions) · [Change log](#change-log)

How to read this: anything marked `[ASSUMPTION]` is a proposal the owner hasn't
confirmed, and so is every value in a Numbers table. A decision id (`D-NNNN`)
points to the owner's answer. The rest comes from the owner's brief and
messages. Don't build on an unconfirmed point without asking.

## Summary

A 3D action RPG. A portal appears in the player's home, the hub, and leads to
another world. The player goes through to fight, gather and find people to
rescue, brings the haul home to craft gear and improve the hub, and learns to
make portals of their own. What goes into a portal decides what world is on the
other side. Fighting and crafting skills grow through use and through unlocks.

| | |
|---|---|
| Genre and camera | 3D action RPG, high angled camera that turns in steps (D-0001) |
| Players | Single-player now, built so that co-op can be added later (D-0004) |
| Audience | Players who like action combat and steady crafting progress `[ASSUMPTION]` |
| Platforms and input | Windows PC; keyboard and mouse, and controller `[ASSUMPTION]` |
| Session | One trip to a world takes 15 to 30 minutes `[ASSUMPTION]` |
| Engine | Godot, GDScript; version in `.godot-version` |

## Pillars

All four are proposals drawn from the brief. `[ASSUMPTION]`

1. **You make the world you visit.** Portal ingredients have effects the player
   can predict. Rules out worlds that are only a random roll.
2. **You become what you do.** Using a discipline improves it. Rules out
   classes and a general character level.
3. **Everything comes home.** Every trip gives the hub something: materials, a
   person or knowledge. Rules out rewards that are only money or score.
4. **Readable before pretty.** Shapes and colours show what is dangerous and
   what is useful, even at low resolution. Rules out effects that hide attacks.

## Core loop

```
make a portal → pack → explore, fight, gather, rescue → return → process and craft
     ↑                                                                 ↓
     └────────── better portals ← better hub, gear and skills ←────────┘
```

- **Seconds:** read an enemy, attack, dodge, use a skill ([combat](features/combat/design.md)); strike a tree or ore vein.
- **Minutes:** choose where to go in the world, and whether to push on or carry the haul home ([portals](features/portals/design.md)).
- **Between trips:** craft, improve a station, choose skills ([skill paths](features/skill-paths/design.md)), plan the next portal and pack for it ([inventory](features/inventory/design.md)).

### Progression ladder

Each step needs something from the one before, so there is always a next goal.
Material names and the number of steps are placeholders. `[ASSUMPTION]`

| Step | World danger | New material | It makes possible |
|---|---|---|---|
| 1 | 1, the first portal | Wood, stone, copper | Smelter, forge, copper gear, the first portal made by hand |
| 2 | 2 | Iron, crystal | Iron gear, enchanting table, portal modifiers |
| 3 | 3 | Silver, essence | Silver gear, stronger enchantments, a second open portal |

## Feature index

| Feature | Status | Scope | Summary | Docs |
|---|---|---|---|---|
| Combat | designed | first version | Melee, ranged and magic against enemies that show their attacks | [design](features/combat/design.md) |
| Enemies and bosses | designed | first version | Few base enemies varied by modifiers; one boss per portal | [design](features/enemies/design.md) |
| Skill paths | designed | first version | Six disciplines that grow through use and unlocks | [design](features/skill-paths/design.md) |
| Portals and worlds | designed | first version | Ingredients decide the generated world | [design](features/portals/design.md) |
| Camera and controls | implemented | first version | Angled camera, aiming with mouse or stick | [design](features/camera-and-controls/design.md) |
| Pixelated cel-shaded look | implemented | first version | Low-resolution picture, stepped light, outlines | [design](features/pixelated-look/design.md) |
| Gathering | idea | first version | Trees, ore and plants; tools decide what can be gathered | — |
| Inventory and equipment | designed | first version | All three weapon types, but limited space on a trip | [design](features/inventory/design.md) |
| Smithing | idea | first version | Process ore, then make weapons, armour and tools | — |
| Enchanting | idea | first version | Add magical effects to items that already exist | — |
| Hub stations | idea | first version | Processing and crafting stations with upgrades | [look](features/hub/design.md) |
| Save and load | idea | first version | Hub, character and open worlds survive quitting | — |
| Rescued NPCs | idea | first version | Found in worlds, live in the hub, improve it | — |
| Food and potions | idea | later | Temporary benefits | — |

## Milestones

Each ends in something the owner can play. Fighting comes before the loop (D-0005). What
M4 and M5 hold is a proposal. `[ASSUMPTION]`

1. **M1, fight in a test room:** camera, look, pill-shaped player, melee, one
   enemy. Done when the owner has played it and says the look and the feel are
   worth building on.
2. **M2, deeper fighting:** a switch to Jolt physics, bow, magic, a second enemy and the
   first boss, in a fixed forest. Done when beating the boss rewards switching weapons
   (M-0010, M-0016 to M-0019).
3. **M3, one full loop:** a small hub, the first portal, one generated world,
   gathering, a smelter and a forge, saving. Done when a player can bring copper
   home, make a sword and go back with it, also after a restart (M-0011 to M-0015).
4. **M4, make your own portals:** ingredients, three biomes, skill paths, enchanting,
   enemy modifiers and more bosses. Done when two different portals give two clearly
   different worlds.
5. **M5, a living hub:** station upgrades, rescued NPCs, homes. Done when a
   rescued NPC changes what the hub can do.

## Direction

- **Setting:** fantasy, with no story decided. Why the portal appears is open.
- **Characters:** the player, NPCs and enemies are plain pill shapes at first.
  Colour, size and held items tell them apart. `[ASSUMPTION]` Facing must be
  visible, for example with a simple visor. `[ASSUMPTION]`
- **Objects:** buildings, stations, trees and rocks are solid meshes and can be
  more detailed from the start.
- **Look:** pixelated and cel-shaded: a 640×360 picture scaled up in whole steps,
  3 steps of light, 1-pixel outlines ([design](features/pixelated-look/design.md)).
- **Sound:** undecided.

### Room for co-op

Co-op isn't in the first version, but features must not make it impossible
(D-0004). What that means in practice is a proposal: `[ASSUMPTION]`

- Rules never assume there is only one player. An enemy picks a target from a
  list of players, even while that list holds one.
- What belongs to a character (skills, gear, bag) is stored apart from what
  belongs to the hub and its worlds.
- Game rules change the state in one place. Input asks for an action, and the
  screen only shows the result.
- A world can be rebuilt from its ingredients and seed, plus a list of changes.
- No networking code, and no co-op testing, until co-op is planned.

## Decisions

The files in [.agentic/decisions](../.agentic/decisions) hold the options and the
owner's answers.

- [D-0001](../.agentic/decisions/D-0001-camera.md): high angled camera, turning in steps.
- [D-0002](../.agentic/decisions/D-0002-skill-unlocks.md): each skill opens in one way, by use or by a find.
- [D-0003](../.agentic/decisions/D-0003-world-lifetime.md): portals stay open until the player closes them, with room for special cases.
- [D-0004](../.agentic/decisions/D-0004-players.md): single-player now, co-op later.
- [D-0005](../.agentic/decisions/D-0005-second-milestone.md): deeper fighting first, then the loop.
- [D-0006](../.agentic/decisions/D-0006-world-shape.md): forests are open, caves are open areas joined by paths.
- [D-0007](../.agentic/decisions/D-0007-cost-of-dying.md): dying leaves the trip's materials behind to fetch, and loses its experience.
- [D-0008](../.agentic/decisions/D-0008-open-worlds-and-updates.md): an update that breaks open worlds rebuilds them on launch.
- [D-0009](../.agentic/decisions/D-0009-experience-on-return.md): a trip's experience counts once the player is home.
- [D-0010](../.agentic/decisions/D-0010-rebuilt-worlds.md): after a rebuild the player wakes at the camp, with a sack of what was left.

## Open questions

The draft works without answers to these, but each needs one before its feature
is built.

- **Goal of the game:** is there an ending? Assumed: no ending in the first
  version; mastering portals is the goal.
- **Co-op:** how many players, and whose hub is it? Not needed until co-op is
  planned.
- **Survival:** the brief's survival disciplines are gathering, smithing and
  enchanting. Assumed: no hunger, thirst or temperature.
- **Hub layout:** assumed: stations and homes go on fixed plots, not placed
  freely.
- **Hub safety:** assumed: the hub is never attacked.
- **NPC roles:** assumed: each has one profession that improves one station or
  teaches a skill. No friendships or daily routines.

Risks, and how to find out:

- **Do the low resolution and a moving camera look good together?** M1 tests it
  before other art is made.
- **Do generated worlds feel different, or only look different?** M4 compares
  worlds from different portals in play.
- **Is six disciplines too many?** Each must change what the player does, not
  only a number. Check after M4 before adding skills.

## Change log

**0.7 (2026-12-30):** the bow, magic, an enemy that shoots and a forest to fight in are built ([combat](features/combat/design.md), [enemies](features/enemies/design.md)).

**0.6 (2026-12-30):** fighting comes before the loop, and the shape of worlds, the cost of dying and updates are decided (D-0005 to D-0010).

**0.5 (2026-12-29):** pixelated cel-shaded look built and accepted ([design](features/pixelated-look/design.md)).

**0.4 (2026-12-29):** camera and controls built and accepted ([design](features/camera-and-controls/design.md)).

**0.3 (2026-12-29):** three weapons at once and limited travel space ([inventory](features/inventory/design.md)).

**0.2 (2026-12-29):** bosses and enemy modifiers designed ([enemies](features/enemies/design.md)).

**0.1 (2026-12-29):** first draft from the owner's brief.
