# Enemies and bosses

**Status:** designed · **Updated:** 2026-12-29 · [GDD](../../GDD.md)

A small set of enemies stays interesting because modifiers change how they fight,
and every world holds one boss that asks the player to use everything they carry.
Serves "Readable before pretty".

From the owner on 2026-12-29: worlds have bosses that appear only once per
portal; each boss has an archetype that rewards making the most of the player's
arsenal; and modifiers make a small pool of enemies harder and more varied, and
are triggered in special cases. The details below are proposals. `[ASSUMPTION]`

## Rules

**Enemies**

1. There are three base roles: a rusher that closes in, a shooter that keeps its
   distance, and a brute with slow, heavy attacks.
2. A biome changes how a role looks and one thing about how it fights. It doesn't
   add new roles.

**Modifiers**

3. A modifier changes how an enemy must be fought, not only its health or damage.
   It always shows, by colour or shape, before the fight starts.
4. Normal enemies have no modifier. A special case adds one:

   | Special case | Effect |
   |---|---|
   | The portal was made with an enemy modifier | Some enemies in that world get it |
   | The enemy guards a place of interest | The group's leader gets one |
   | The world is danger 3 | A few enemies anywhere get one |

5. First modifiers:

   | Modifier | What changes | What it asks of the player |
   |---|---|---|
   | Shielded | Blocks hits from the front | Get behind it, or break the shield with a heavy attack |
   | Volatile | Explodes shortly after dying | Finish it from a distance, or move away |
   | Warded | Takes little damage from magic | Use a weapon |
   | Swift | Moves and attacks faster | Dodge, then strike |
   | Bonded | Heals others nearby | Defeat it first |

**Bosses**

6. Every world has one boss, in a place of interest far from the entrance. The
   player chooses whether to fight it.
7. Once defeated, it doesn't come back while that portal is open. A new portal
   makes a new world with its own boss.
8. If the player dies or leaves the fight, the boss returns to full health.
9. Each boss has an archetype with phases that favour different tools. The right
   tool is clearly faster, but any weapon can win, so no player gets stuck.

   | Archetype | How it fights | What works best |
   |---|---|---|
   | Colossus | Slow, armoured, weak spots open after its attacks | Heavy melee on the body, full bow draws on the weak spots |
   | Flyer | Attacks from the air, lands when hurt | Ranged in the air, melee on the ground |
   | Summoner | Hides behind a ward and calls enemies | Magic on groups, melee to break the ward |

10. A boss always drops something ordinary enemies don't: a material of the
    world's tier, and at times a [found skill](../skill-paths/design.md).

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Boss fight length | 2 to 4 | min | Fights that drag |
| Boss health | 600 | points | At danger 1 with starting gear |
| Damage with a favoured tool | 150 | % | Is switching worth it, without being forced? |
| Damage with a poor tool | 75 | % | |
| Modifiers on one enemy | 1 | modifier | |
| Enemies with a modifier at danger 3 | 10 | % | |
| Boss archetypes in the first version | 3 | archetypes | |

## Edge cases

- Quitting during a boss fight counts as leaving it.
- Loot from a defeated boss stays on the ground while the portal is open.

## Open questions

- The player carries two weapons ([combat](../combat/design.md)). Is that enough
  for bosses that favour three kinds of attack, or should there be three slots?
- Can bosses have modifiers too? Assumed: not in the first version.

## History

- 2026-12-29: designed.
