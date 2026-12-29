# Combat

**Status:** designed · **Updated:** 2026-12-29 · [GDD](../../GDD.md)

Fights are short and readable: see the enemy prepare, move out of the way, strike
back. Melee, ranged and magic are three ways to solve the same fight, and the
player can mix them. Serves "Readable before pretty".

The brief asks for action combat with melee, ranged and magic. Unless a
rule says otherwise, the rules and numbers below are first proposals. `[ASSUMPTION]`

## Rules

1. The player moves in any direction and faces the aim point: the mouse, or the
   right stick.
2. The player carries a melee, a ranged and a magic weapon at once, as the owner
   decided on 2026-12-29, and switches between them at any time outside an
   attack. [Inventory](../inventory/design.md) says what else fits on a trip.
3. **Melee** has a light attack and a slower heavy attack. Heavy attacks
   interrupt normal enemies.
4. **Ranged** draws while the button is held. A full draw does more damage and
   flies farther. Basic arrows never run out; special arrows are crafted.
5. **Magic** spends focus, which refills over time. Without enough focus, the
   spell doesn't start.
6. A dodge costs stamina and makes the player untouchable for part of it. Heavy
   attacks also cost stamina. Light attacks don't.
7. Every enemy attack shows a warning before it can hit.
8. Damage taken is `damage × 100 / (100 + armour)`, rounded once at the end.
9. At zero health the player wakes in the hub. [Portals](../portals/design.md)
   says what is lost.
10. [Enemies and bosses](../enemies/design.md) says who the player fights.

## Numbers

Values for starting gear in a danger 1 world.

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Player health | 100 | points | Dying without knowing why |
| Normal enemy health | 30 | points | Three light hits; fights that drag |
| Normal enemy damage | 15 | points | Seven hits to die without armour |
| Light attack | 10 | damage | |
| Heavy attack | 25 | damage | Is it ever worth the wait? |
| Heavy attack stamina | 30 | points | |
| Bow, quick / full draw | 8 / 20 | damage | Safer than melee, so it should kill slower |
| Bow full draw time | 0.8 | s | |
| Magic bolt | 15 | damage | |
| Magic bolt focus | 10 | points | |
| Focus, total / refill | 100 / 5 | points / points per s | Waiting around for focus |
| Stamina, total / refill | 100 / 30 | points / points per s | |
| Dodge stamina | 25 | points | Four dodges in a row, then a pause |
| Dodge length / untouchable | 0.4 / 0.25 | s | |
| Shortest enemy warning | 0.5 | s | Hits that feel unfair |

## Edge cases

- A dodge pressed during an attack starts when the attack's hit is over.
- One swing hits each enemy at most once.
- Attacks don't hurt NPCs.
- Changing gear keeps current health, limited to the new maximum, so it never heals.

## Open questions

- Blocking or parrying with a shield: left out of the first version?
- Damage types such as fire and frost: assumed to arrive with enchanting.

## History

- 2026-12-29: designed.
