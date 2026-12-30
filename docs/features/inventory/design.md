# Inventory and equipment

**Status:** designed · **Updated:** 2026-12-29 · [GDD](../../GDD.md)

Packing for a trip is a decision. The player has a weapon for every kind of
fight, but what else they bring takes the space they need for the haul home.
Serves "You make the world you visit": knowing the world is what makes packing
interesting.

From the owner on 2026-12-29: the player can carry all three weapon types at
once, and space for equipment and items is limited on a trip, so the player should
plan. The details below are proposals. `[ASSUMPTION]`

## Rules

1. The player wears one melee, one ranged and one magic weapon, one set of armour,
   and one tool each for wood and ore. Worn items take no bag space.
2. Everything else goes in the bag, which has a fixed number of slots: materials,
   special arrows, and spare weapons, armour or tools.
3. Equal materials share a slot up to a stack limit. Each piece of gear takes a
   whole slot.
4. Worn gear can be swapped with gear from the bag during a trip, but not during a
   boss fight.
5. When the bag is full, new items stay on the ground. Nothing is lost silently.
6. The hub has storage with far more room. Stations use materials from storage
   directly.
7. Before the player steps through a portal, the game shows what is known about
   that world next to what they are carrying.
8. Hub upgrades add bag slots, in small steps.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Bag slots at the start | 16 | slots | Full after 15 to 20 minutes, not after 5 |
| Bag slots at most | 28 | slots | Planning should still matter |
| Materials per slot | 20 | items | |
| Special arrows per slot | 20 | arrows | |
| Hub storage at the start | 100 | slots | |

## Edge cases

- Crafting checks that the result fits before it uses any materials.
- Dying keeps worn gear and spare gear in the bag. [Portals](../portals/design.md)
  says what happens to materials.

## Open questions

- An open portal lets the player empty the bag at home and return. Is the walk
  back enough of a cost for limited space to matter? Check in M3.

## History

- 2026-12-29: designed.
