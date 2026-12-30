# M-0015: Save and load

Status: accepted
Board: https://github.com/Jurzo/noname-rpg/issues/32

## Goal

The player can quit at any time and go on later without losing anything. This completes M3:
bring copper home, make a sword and go back with it, also after a restart.

## Not included

- Several saves to choose from, cloud saves and a full main menu.

## Acceptance

- P1: The chest, stations, sword, bag, health and place, and the open world with what is
  gone from it, are the same after quitting and starting again, in the hub and in a world.
  Check: a new test
- P2: If the game stops in the middle of saving, the previous save still loads. Check: a
  new test
- P3: A damaged save gives a clear message and is kept, not overwritten. Check: a new test
- P4: A save from an older version still loads. Its open world is as it was, unless the
  generator has changed so that it no longer fits: then it is rebuilt on launch (D-0008), and
  a player who was inside wakes at the camp in the hub, with what lay in the world in a loot
  sack beside them (D-0010). Check: a new test with stored old saves
- P7: Changing what the generator makes without raising its version fails the check. Check:
  a new test that compares known seeds
- P5: Saving causes no visible stutter. Check: measured on the owner's computer
- P6: The whole loop is worth building on. Check: the owner plays it with a restart in the
  middle, and the answer is recorded in this mission

## Plan

Needs M-0014. Proposals that the owner accepts with this mission:

- The game saves by itself: when going through the portal, building or making something, once
  a minute, and when quitting. There is one save.
- When the game starts, it goes straight on from the save. A new game can be started from a
  small pause menu, which asks first.
- The camp of D-0010 is the campfire in the hub. If the player was at home when the world
  was rebuilt, the sack lies there too, without the scolding.
- The NPC who scolds the player is a plain pill who says one line and leaves. Who it is
  waits until NPCs are designed.
- After loading inside a world, living enemies are back at their places with full health.

What belongs to the character is saved apart from the hub and the world (D-0004). The save
carries a version number. The world is saved as its seed, the generator's version and the
list of changes. The missions before this one must keep their state in plain data, so
that this one only has to write it down.

Project skills to read first: `save-systems`, `godot-resources`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30. Nothing is built yet.
- Next: build it after M-0014. The camp and the NPC in the plan came after it was accepted,
  from D-0010. How they are read there is an agent's proposal, so confirm it first.
- Tried and rejected: nothing yet.
