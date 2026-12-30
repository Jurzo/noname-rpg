# Enemies and bosses

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../GDD.md)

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
3. An enemy notices a player within 8 m, unless a wall is in between, and
   follows until no player stands. Others within 5 m come along. It goes for the
   nearest player, around obstacles and other enemies.
4. While it warns, it turns after its target, and the ground that the attack will
   cover turns red. Then it keeps its direction. A rusher leans back meanwhile. A
   shooter holds a growing ember, and its red lane ends at the first thing in the way.
5. A heavy attack stops what an enemy is doing and leaves it helpless for a moment.
   A light attack doesn't.
6. Enemies don't hurt each other. A shot flies through other enemies, but stops at
   whatever is solid, so a tree or a rock gives cover.
7. A shooter keeps its distance and backs off from a player who comes close. It is slower
   than the player, so it can be caught. When something is in the way of its shot, it walks
   to the nearest place with a free line. Two shooters don't share a place. Others that are
   held up for a second walk through a shooter, so it can't close a narrow way.
8. A rusher is a dark red pill with horns. A shooter is slimmer and coral, with a dark
   pointed hat and an ember, so that they can be told apart at a glance.

**Modifiers**

9. A modifier changes how an enemy must be fought, not only its health or damage.
   It always shows, by colour or shape, before the fight starts.
10. Normal enemies have no modifier. A special case adds one:

    | Special case | Effect |
    |---|---|
    | The portal was made with an enemy modifier | Some enemies in that world get it |
    | The enemy guards a place of interest | The group's leader gets one |
    | The world is danger 3 | A few enemies anywhere get one |

11. First modifiers:

    | Modifier | What changes | What it asks of the player |
    |---|---|---|
    | Shielded | Blocks hits from the front | Get behind it, or break the shield with a heavy attack |
    | Volatile | Explodes shortly after dying | Finish it from a distance, or move away |
    | Warded | Takes little damage from magic | Use a weapon |
    | Swift | Moves and attacks faster | Dodge, then strike |
    | Bonded | Heals others nearby | Defeat it first |

**Bosses**

12. Every world has one boss, in a place of interest far from the entrance. The
    player chooses whether to fight it.
13. Once defeated, it doesn't come back while that portal is open. A new portal
    makes a new world with its own boss.
14. If the player dies or leaves the fight, the boss returns to full health.
15. Each boss has an archetype with phases that favour different tools. The right
    tool is clearly faster, but any weapon can win, so no player gets stuck.

    | Archetype | How it fights | What works best |
    |---|---|---|
    | Colossus | Slow, armoured, weak spots open after its attacks | Heavy melee on the body, full bow draws on the weak spots |
    | Flyer | Attacks from the air, lands when hurt | Ranged in the air, melee on the ground |
    | Summoner | Hides behind a ward and calls enemies | Magic on groups, melee to break the ward |

16. The colossus is a giant of old wood with antlers and a stone mask, about 4 m tall. Its
    heart is behind ribs. After a slam or a sweep it kneels, tired, and the ribs open: the
    heart is its weak spot, and shows only from the front.
17. It slams the ground in front of it, sweeps all around it, and throws a stone at a player
    who stays far away, or whom it doesn't get close enough to strike for a while. A red circle shows where the stone will land. Below half health it
    calls two rushers, once, and rests for a shorter time between attacks.
18. Full heavy melee attacks on its body and full bow draws on its open heart do the damage
    of a favoured tool. Light attacks and quick draws on its body do that of a poor one.
    Everything else does the normal damage.
19. Its body keeps poison out. Only a bolt that hits the open heart poisons it. This is a
    trial, and `keeps_poison_out` in `scenes/colossus/colossus.tscn` turns it off.
    `[ASSUMPTION]`
20. Its health shows in a long bar at the bottom of the screen during the fight.
21. A boss always drops something ordinary enemies don't: a material of the
    world's tier, and at times a [found skill](../skill-paths/design.md).

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Rusher speed | 4.5 | m/s; the player walks 5 | Running away for ever, or never getting away |
| Rusher attack, warning / hit / recovery | 0.5 / 0.1 / 0.6 | s | Hits that feel unfair |
| Rusher reach / width | 1.6 / 100 | m to the target's side / degrees | |
| Enemy helpless after a heavy attack | 0.6 | s | Is the heavy attack worth it? |
| Shooter health / damage | 20 / 10 | points | |
| Shooter distance | 6 to 9 | m; farther than 9 m it may be outside the picture | Chasing it for ever |
| Shooter speed | 3.5 | m/s; the player walks 5 | |
| Shooter, warning / from one shot to the next | 0.7 / 2 | s | Hits that feel unfair |
| Shot, speed / flight | 9 / 13 | m/s / m | Is a step aside enough? |
| Boss fight length | 2 to 4 | min | Fights that drag |
| Boss health | 1500, on trial; 600 was designed | points | At danger 1 with starting gear. Does the fight take 2 to 4 minutes? |
| Colossus slam, warning / open heart / damage | 1.0 / 3.0 / 25 | s / s / points | Is it clear when the heart is open? |
| Colossus slam, reach / width | 4.2 / 90 | m / degrees | |
| Colossus sweep, warning / open heart / damage | 1.1 / 2.5 / 20 | s / s / points | |
| Colossus sweep, reach | 3.6 | m, all around | Can it be walked out of? |
| Colossus throw, warning / damage / radius | 1.5 / 15 / 1.8 | s / points / m | Is keeping away too safe? |
| Colossus throws at a player farther than | 6 for 1.2 | m for s | |
| Colossus throws after not getting close for | 3.5 | s | Can it be kept away for ever? |
| Colossus goes from its place at most | 7.5 | m | |
| Colossus speed | 2.8 | m/s; the player walks 5 | |
| The fight starts within / ends beyond | 8 / 14 | m from the boss / from its place | |
| Damage with a favoured tool | 150 | % | Is switching worth it, without being forced? |
| Damage with a poor tool | 75 | % | |
| Modifiers on one enemy | 1 | modifier | |
| Enemies with a modifier at danger 3 | 10 | % | |
| Boss archetypes in the first version | 3 | archetypes | |

## Edge cases

- Quitting during a boss fight counts as leaving it.
- Loot from a defeated boss stays on the ground while the portal is open.

## Open questions

- Can bosses have modifiers too? Assumed: not in the first version.
- Hidden weaknesses, an idea from the owner on 2026-12-30 and not built: "Some enemies could
  have hidden vulnerabilities to the magic effects that cause them to take more damage and
  maybe even freeze some enemies (some that could be considered "wet"). And some enemies
  could be immune to poison (like rock based monsters)." To decide before building it:
  which enemies count as wet, what freezes them and for how long, how much more damage a
  weakness does, and how a player finds one out.

## History

- 2026-12-29: designed.
- 2026-12-29: the rusher built (M-0005), in `scenes/rusher/`. Its health and damage
  are the normal enemy's in [combat](../combat/design.md).
- 2026-12-30: the shooter built (M-0018), in `scenes/shooter/`. What all enemies share is
  in `scenes/enemies/`.
- 2026-12-30: the colossus built (M-0019), in `scenes/colossus/`. The owner picked its look,
  the antlers, from three rough shapes. Its health of 1500 and rule 19 are an agent's picks,
  for the owner to judge by playing.
