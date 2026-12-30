# Portals and worlds

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../GDD.md)

A portal is a recipe for a world. The player learns what each ingredient does and
gets better at making the world they need: more iron, a harder fight, a person to
rescue. Serves "You make the world you visit".

From the brief: a first portal appears in the hub, the player then learns to
manage portals, and how a portal is made decides the world that is generated.
Worlds hold resources, enemies and possibly NPCs to rescue. Portals stay open
until the player closes them, with room for special cases, as decided in
[D-0003](../../../.agentic/decisions/D-0003-world-lifetime.md). The rest is a
proposal. `[ASSUMPTION]`

## Rules

**Making a portal**

1. The first portal appears without the player's help. It always leads to a
   danger 1 forest, and it can always be opened again for free, so the player can
   never get stuck.
2. Later portals are made at the portal frame in the hub from three kinds of
   ingredient:

   | Ingredient | Amount | Decides |
   |---|---|---|
   | Core | 1 | Biome: terrain, resources and enemy types |
   | Charge | 1 | Danger: enemy strength and material tier |
   | Modifier | 0 to 2 | One change, such as more ore, tougher enemies or a sign of a lost person |

3. Before opening, the frame shows what the player already knows about the
   ingredients. An unknown effect shows as unknown until it has been used once.
4. Learning to manage portals comes in steps: open the first portal, choose the
   core, choose the charge, add modifiers, keep two portals open. Each step comes
   from upgrading the portal frame.
5. The same ingredients give a similar world, never the same one.

**While it is open**

6. A portal stays open until the player closes it. This is the default, not a
   fixed rule: how a portal closes is a property of that portal, so a special one
   can behave differently. The player can come and go freely. Gathered resources and defeated enemies
   stay gone.
7. Closing the portal, or replacing it, removes the world for good. The game says
   what would be lost and asks first.
8. After dying, the player wakes in the hub with all gear. Materials gathered on
   that trip stay where the player died and can be fetched while the portal is
   open. Dying again before fetching them loses the older pile. The experience
   gained on that trip is lost (D-0007).

**Generating a world**

9. A world comes from its ingredients and one seed. The same two give the same
   world every time, so a problem can be repeated and tested.
10. It is built in this order: terrain, places of interest, resources, enemies
    and the boss, people to rescue.
11. Every place of interest, the [boss](../enemies/design.md), and enough resources to pay for the next portal, can
    be reached from the entrance. A world that fails this is generated again.
12. Danger rises with distance from the entrance. No enemy starts near it.
13. The biome decides the shape: a forest is one open area, and a cave branches into open
    areas joined by paths (D-0006).

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| World size | 200 × 200 | m | Empty walking |
| Places of interest | 5 to 8 | per world | |
| Safe area around the entrance | 20 | m | |
| Biomes in the first version | 3 | biomes | Forest, cave and ruins as placeholders |
| Danger levels in the first version | 3 | levels | |
| Portals open at once | 1, then 2 | portals | |
| Worlds with a person to rescue | 20, or 100 with the modifier | % | |

## Look of the crystal cave

The inside of a giant geode, violet and dark. On 2026-12-29 the owner chose it from
three rough versions: "Cave A", and approved the finished one on 2026-12-30
(M-0008).

See it: open `scenes/concepts/crystal-cave/cave.tscn` and press F6. The player walks
as in the game. Keys 1 to 4 go to the entrance, the chamber, the dark passage and the
boss, and Z switches between near and far.

**Shapes**

- Rock is cut into large flat facets, with wavy layers on the walls.
- It is underground because the rock above is cut away: the walls end 2.8 m up in a
  black top, with a paler rim along the cut. Pillars with the same black top once
  reached the ceiling. Rock, pillars, crystals and the portal fade while they
  hide the player. Enemies stay solid.
- What looks solid is solid, down to the small crystals on the floor.
- Scenery crystals are long, six-sided and pointed, and burst out of the foot of a
  wall in bunches, up to 6.4 m long.
- What can be gathered grows out of the walls, about 1 m up, so that it doesn't block
  narrow ways. The owner asked for this on 2026-12-30. Crystal is pale ice blue on
  dark stones, a colour no scenery has. Iron looks like real ore: rust-brown lumps
  with patches of ochre and dull grey metal.
- The portal home is the hub's ring of rough stones, in this world's stone.

**Light:** crystals light the floor around them, and they get hotter in colour
towards the boss: blue-violet at the entrance, violet in the chamber, none in the
passage, pink in the boss's hall. A soft light follows the player.

| Light | Value |
|---|---|
| From above | `c8b6f4`, energy 0.55, 56° above the ground |
| In the shade | `8674c0`, energy 0.42 |
| Crystals on the ground | `8f78ff` entrance, `a860ff` and `c070ff` chamber, `ff5cc8` boss |
| Around the player | `fff0d8`, energy 0.9, reaches 5 m |

| Surface | Colour |
|---|---|
| Floor | `72639a`, `7f70a8` |
| Walls | `5b4692`, `4a3880` |
| Rim and top of the cut rock | `33285c`, `120d20` |
| Violet crystal | `6a2fd0`, `a456ff`, `e3b0ff` |
| Pink crystal | `b02fa8`, `f062d8`, `ffc9f2` |
| Crystal to gather | `3fa8c8`, `8df0ff`, `ffffff` |
| Stones around it | `3a3d4a` |
| Iron: ore, ochre, metal | `c4663a`, `f0b060`, `a09eae` |
| Portal stone | `8d7fae` |
| Enemies | `d23a46`, eyes `ffd24a`, as in the forest |

The floor leans to purple rather than blue, so that the player's blue (`3d8cd9`)
stands out. The boss's looks, and the layout, are placeholders for the picture.

## Look of the forest

The first world is a forest of giant old trees that shut out the sky, with pools of
sunlight. On 2026-12-29 the owner chose it from three rough versions: "C, the
objects obstructing view of the player should fade slightly". The others were cold
pines by a stream and red birches. The owner approved the finished
picture on 2026-12-30: "Forest looks great" (M-0007).

See it: open `scenes/concepts/forest/forest.tscn` and press F6. The player walks as
in the game, and Z switches between near and far. The layout is only for the
picture.

1. Trunks are as wide as a house, stand on spread roots and go up out of the
   picture. They are scenery and can't be gathered.
2. What can be gathered is brighter than everything around it: small yellow trees,
   near-white blocks of stone, and dark rocks with orange lumps and green rust.
3. The entrance is warm: brown leaves on the ground, green ferns, red mushrooms, and
   flowers only around the portal.
4. Farther in it gets cold and dark: violet ground, grey-blue trunks, bigger violet
   mushrooms, bare thorns and more shade.
5. A path of moss leads from the portal to a place of interest. Here that is a
   hollow, broken giant with pink eyes in the dark.
6. Unlike the hub, it has no grass, fences, straight lines or anything built, apart
   from the portal.
7. Enemies are red, and nothing else in the wild part is. The player's blue is only
   in the portal and, darker, in water.

8. Whatever looks solid stops the player: trunks, roots, logs, rocks, stumps,
   mushrooms and thorns. Ferns, flowers, leaves, moss paths and shallow water don't.
   It is only as high as it looks, so that shots pass over what is low.

The game starts in a fixed forest of 60 × 60 m, `scenes/forest/`, until worlds are
generated (M-0018). Logs and thorns close it off. The start is in the west, and three
clearings with enemies lie along the moss path, each harder than the one before. Trunks
stand beside and behind a clearing, seen with the camera as it starts, because they would
hide the fight. Lower things give cover inside.

| Light | Value |
|---|---|
| Sun | `ffe6b0`, energy 1.1, 62° above the ground, from the front left |
| Light in the shade | `9c98d8`, energy 0.72 |
| Shade | round patches from unseen leaves 18 m up, more and larger farther in |
| Danger on the ground | `ff5a9a`, reaches 4.4 m |

Two colours mean a surface with patches of both.

| Surface | Entrance | Farther in |
|---|---|---|
| Ground | `a5794f`, `966c48` | `4a4668`, `423f5f` |
| Bark | `6e4a44`, `5c3d3a` | `4a4a5a`, `3e3f50` |
| Ferns | `5cc08a` | `3f8a8a` |
| Mushrooms, dots | `b8563f`, `f3dfb8` | `7a4fa8`, `c79af0` |
| Moss path | `6fae62`, `62a05a` | the same |
| Moss on trees | `5aa86a` | the same |
| Water | | `1f4668`, `2f6a8a` |

| To gather, or to fight | Colour |
|---|---|
| Trees | `d8e850`, `ecf47a`; trunk `e8c08a` |
| Stone | `e6e4de` |
| Copper | `ff8b3a` and rust `4fd0b0` on `5b5866` |
| Enemies | `d23a46`, eyes `ffd24a` |

## Edge cases

- Quitting inside a world: the player continues in the same place after loading.
- Closing a portal while inside its world isn't possible.
- A person already found but not brought home is lost with the world. The
  closing message names them.
- A new version of the game may generate worlds differently. If an open world no
  longer fits, it is rebuilt when the game starts (D-0008). A player who was
  inside wakes at the camp in the hub, with what lay in the world in a loot sack, and an
  NPC scolds them for sleeping in a dangerous place (D-0010).

## Open questions

- Which special portals should there be? None are planned yet. Ideas: an unstable
  portal that closes after a set time. The player should know before stepping in.
- Does the player bring a rescued person home by escorting them, or do they go
  through the portal by themselves? Assumed: by themselves, once the enemies
  around them are defeated.

## History

- 2026-12-29: designed.
- 2026-12-29: look of the crystal cave chosen from three rough versions (M-0008).
- 2026-12-29: look of the forest chosen from three rough versions (M-0007).
- 2026-12-30: look of the forest approved (M-0007).
- 2026-12-30: a fixed forest to fight in (M-0018).
- 2026-12-30: shape of worlds, cost of dying and updates decided (D-0006 to D-0010).
