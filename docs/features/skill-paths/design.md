# Skill paths

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../GDD.md)

The player grows by doing. Swinging a sword improves melee, working the forge
improves smithing, and discoveries out in the worlds add skills that practice
alone can't. Serves "You become what you do".

From the brief: skill paths open through experience (continued use) or unlocks,
and the disciplines are the six below. That each skill opens in one way, by use or
by a find, is decided in
[D-0002](../../../.agentic/decisions/D-0002-skill-unlocks.md). The example
skills and the other rules are proposals. `[ASSUMPTION]`

| Group | Discipline | Grows when the player | Example practice skill | Example found skill |
|---|---|---|---|---|
| Combat | Melee | lands melee hits | Third hit in a row strikes a wide arc | Leap attack |
| Combat | Ranged | lands ranged hits | Full draw goes through one enemy | Arrow that pins an enemy |
| Combat | Magic | hits with spells | Bolt splits in two | Short teleport |
| Survival | Gathering | gathers from a source | Chance of extra material | Sense rare sources nearby |
| Survival | Smithing | processes or makes items | Costs less material | Make weapons with a special trait |
| Survival | Enchanting | enchants items | Take an enchantment off intact | Two enchantments on one item |

## Rules

1. Each discipline has its own level, from 0 to 20. There is no character level.
2. Useful actions give experience to the discipline they used. Missed attacks and
   cancelled work give none.
3. Every skill belongs to one discipline and opens in exactly one way: as a
   practice skill or as a found skill.
4. A **practice skill** opens by itself when its discipline reaches a level.
5. A **found skill** opens through a discovery: a tome, a rescued NPC who teaches
   it, or a boss. It has no level requirement.
6. Skills are passive or active. Passive skills always work. Active skills need
   a slot, so the choice of active skills is the player's build.
7. Slots can be changed in the hub, free of charge.
8. An action gives less experience when it is far below the player's level, so
   the fastest growth is in worlds that are a challenge.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Highest level | 20 | level | |
| Experience for the next level | 100 + 50 × current level | points | 11,500 in total |
| Hit that deals damage | 5 | points | |
| Source gathered | 10 | points | |
| Item processed / made / enchanted | 5 / 25 / 25 | points | Making junk only for experience |
| Practice skills at levels | 2, 5, 9, 14, 20 | level | Long gaps without anything new |
| Found skills per discipline | 3 | skills | |
| Active skill slots | 4 | slots | Is choosing hard, but not painful? |
| Low-level action | 25 | % of experience | |

At a guess of 50 points per active minute, the first level takes 2 minutes and
one discipline takes about 4 hours to finish.

## Edge cases

- Finding something that teaches a skill the player already has gives experience
  instead.
- A hit gives experience by the weapon that made it, even after switching weapons.
- Dying on a trip loses the experience gained on it (D-0007). Assumed: experience is given
  on coming home, so dying never takes away levels or skills. That is open (D-0009).

## Open questions

- What counts as "far below the player's level" in rule 8? It needs a danger or
  tier value on every action.
- Do levels give anything besides skills, such as a little more damage? Assumed: no.

## History

- 2026-12-29: designed.
- 2026-12-30: dying loses the experience of the trip (D-0007).
