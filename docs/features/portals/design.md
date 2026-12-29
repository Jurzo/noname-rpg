# Portals and worlds

**Status:** designed · **Updated:** 2026-12-29 · [GDD](../../GDD.md)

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
   | Modifier | 0 to 2 | One change, such as more ore, more enemies or a sign of a lost person |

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
   open. Dying again before fetching them loses the older pile.

**Generating a world**

9. A world comes from its ingredients and one seed. The same two give the same
   world every time, so a problem can be repeated and tested.
10. It is built in this order: terrain, places of interest, resources, enemies,
    people to rescue.
11. Every place of interest, and enough resources to pay for the next portal, can
    be reached from the entrance. A world that fails this is generated again.
12. Danger rises with distance from the entrance. No enemy starts near it.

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

## Edge cases

- Quitting inside a world: the player continues in the same place after loading.
- Closing a portal while inside its world isn't possible.
- A person already found but not brought home is lost with the world. The
  closing message names them.
- A new version of the game may generate worlds differently. How saved open
  worlds survive that must be settled before saving is built.

## Open questions

- Which special portals should there be? None are planned yet. Ideas: an unstable
  portal that closes after a set time, or a boss world that closes when the boss
  falls. The player should know before stepping in.
- Is the world one open area, or areas joined by paths? Assumed: one open area.
- Does the player bring a rescued person home by escorting them, or do they go
  through the portal by themselves? Assumed: by themselves, once the enemies
  around them are defeated.

## History

- 2026-12-29: designed.
