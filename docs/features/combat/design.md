# Combat

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../GDD.md)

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
   flies farther. Basic arrows never run out; special arrows are crafted. An arrow
   hits the first thing in its way. After its flight it falls to the ground and
   hurts nobody. The heavy attack button does nothing with the bow yet.
5. **Magic** spends focus, which refills all the time, also during a spell. Without
   enough focus the spell doesn't start, the focus bar blinks and a note shows above the
   character. The light attack is a bolt, which hits the first thing in its way. The
   heavy one is a blast: a ring on the ground shows where it will hit, and then it hits
   every enemy inside once. It doesn't interrupt enemies.
   Spells do less damage than weapons and have effects instead, as the owner asked on
   2026-12-30: a bolt poisons, and a blast slows. The same effect again starts its time
   over, but doesn't add up. A slowed enemy walks slower, but its attacks keep their
   timing. Poison shows as green bubbles, and a slow as a ring around the body.
6. A dodge costs stamina and makes the player untouchable for part of it. Heavy
   attacks also cost stamina. Light attacks don't. Stamina doesn't refill during
   a dodge or heavy attack. A dodge goes where the player walks, or backwards
   when standing still.
7. Every enemy attack shows a warning before it can hit.
8. Damage taken is `damage × 100 / (100 + armour)`, rounded once at the end.
9. At zero health the player wakes in the hub. [Portals](../portals/design.md)
   says what is lost.
10. An attack slows the player down, and keeps its direction while it can hit.
    The weapon swings from right to left, and hits each target as it gets there.
11. An arrow flies level, but tilts up or down to an enemy in its line, so that a
    difference in height doesn't matter. With a controller it also bends sideways to
    an enemy near the aim, unless a wall is in between or it would hit another anyway.
12. A blast lands where the mouse points, or at the nearest enemy ahead with a
    controller. It lands in front of a wall that is in the way.
13. [Enemies and bosses](../enemies/design.md) says who the player fights.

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
| Light attack, wind-up / hit / recovery | 0.1 / 0.1 / 0.2 | s | Does it answer at once? |
| Heavy attack, wind-up / hit / recovery | 0.4 / 0.15 / 0.35 | s | |
| Reach, light / heavy | 1.8 / 2.2 | m from the player's middle to the target's side | Misses that look like hits |
| Width of the swing, light / heavy | 120 / 160 | degrees | |
| Walking speed during an attack, light / heavy | 50 / 25 | % | |
| Pause when an attack lands, light / heavy | 0.05 / 0.1 | s, only for the attacker | Weight, without feeling stuck |
| Bow, quick / full draw | 8 / 20 | damage | Safer than melee, so it should kill slower |
| Bow full draw time | 0.8 | s | |
| Bow, shortest draw / pause after a shot | 0.15 / 0.3 | s | Is tapping better than drawing? |
| Bow, flight of a quick / full draw | 9 / 18 | m | |
| Arrow speed | 35 | m/s | Aiming ahead of moving enemies |
| Walking speed while drawing | 50 | % | |
| Controller, a shot bends within | 8 | degrees | Shots at the wrong enemy |
| Magic bolt | 5 | damage, before the poison | |
| Poison | 2 for 4 | damage per s / s | Is it worth moving on to the next enemy? |
| Magic bolt focus | 10 | points | |
| Magic bolt, wind-up / recovery | 0.1 / 0.3 | s | |
| Magic bolt, flight / speed | 12 / 22 | m / m/s | |
| Blast | 10 | damage | Is it worth it on a single enemy? |
| Slow | 50 for 3 | % of the walking speed that is left / s | Does it give time to switch weapons? |
| Blast focus | 30 | points | |
| Blast radius | 2.5 | m from its middle to the target's side | |
| Blast, farthest / without an enemy ahead | 10 / 6 | m | |
| Blast, wind-up / recovery | 0.15 / 0.4 | s | |
| Blast, the ground shows it for | 0.4 | s | Enemies that walk out of it |
| Controller, a blast looks for enemies within | 30 | degrees to each side | |
| Walking speed during a bolt / blast | 50 / 25 | % | |
| Focus, total / refill | 100 / 5 | points / points per s | Waiting around for focus |
| Stamina, total / refill | 100 / 30 | points / points per s | |
| Dodge stamina | 25 | points | Four dodges in a row, then a pause |
| Dodge length / untouchable | 0.4 / 0.25 | s | |
| Dodge speed | 9 | m/s, so 3.6 m in all | |
| Early press that still counts | 0.15 | s | Presses that seem lost |
| Shortest enemy warning | 0.5 | s | Hits that feel unfair |

## Edge cases

- A dodge pressed during an attack starts when the attack's hit is over. It cuts the recovery short, but never the hit.
- One swing hits each enemy at most once. A target that dodges through its start
  can still be hit by its end.
- Attacks don't go through walls.
- A dodge pressed during a draw starts at once, and no arrow is shot. Drawing again
  needs a new press.
- A weapon picked during an attack comes to hand when the attack is over. With a drawn
  bow, that is after the shot.
- A dodge pressed during a spell's wind-up starts when the spell is cast. A blast that is
  cast hits even if the player dodges away.
- An arrow passes through a character that dodges, and may hit what is behind.
- Attacks don't hurt NPCs.
- Changing gear keeps current health, limited to the new maximum, so it never heals.

## Open questions

- Blocking or parrying with a shield: left out of the first version?
- Damage types such as fire and frost: assumed to arrive with enchanting.

## History

- 2026-12-29: designed.
- 2026-12-29: melee, stamina and dodge built (M-0004). The melee numbers are in
  `scenes/combat/starting_sword.tres`, and the others in `player_actions.gd`,
  `reserve.gd` and `player.gd`. The owner played them the same day and
  accepted them.
- 2026-12-29: enemies strike back, and the player can be defeated (M-0005). Until
  there is a hub, defeat restarts the test room.
- 2026-12-30: the bow and switching weapons built (M-0016). The bow's numbers are in
  `scenes/combat/starting_bow.tres`, and the controller's help in `player_input.gd`.
- 2026-12-30: magic built (M-0017). The numbers of the spells are in
  `scenes/combat/starting_staff.tres`, and the focus refill in `player_actions.gd`.
- 2026-12-30: enemies that shoot, and fights in the forest (M-0018). Until there is a hub,
  defeat starts the forest over. Health doesn't come back between the fights.
