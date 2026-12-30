# M-0009: Outline the player when hidden

Status: draft
Board: https://github.com/Jurzo/noname-rpg/issues/25

## Goal

The player never loses track of the character. Wherever something hides it, a bright
outline shows through, so that a crowd of enemies, which stay solid, can't swallow it.

@Jurzo's idea, in chat on 2026-12-30: "Enemies should stay solid. Maybe we could add
an outline to the player that is highlighted when the player gets hidden".

## Not included

- Outlines for hidden enemies, loot or anything else.
- Changes to the fade of scenery, or to which things fade.
- A setting to turn the outline off or change its colour.

## Acceptance

- P1: Behind an enemy, a pillar or a crate, the hidden part of the character has a
  bright outline. In plain view the character looks as it does now. Check:
  screenshots of the same places with and without the outline, in the pull request
- P2: The outline is one pixel of the low-resolution picture wide, like the dark
  outlines, and follows the body and the weapon, also in attacks and dodges. Check:
  screenshots and a recording in the pull request
- P3: Behind scenery that fades, the outline shows as well, and the fade itself is
  unchanged. Check: `tests/test_see_through.gd`, and screenshots of the forest concept
- P4: It works for more than one player (D-0004). Check: a new test with two players
- P5: At 1920×1080 on the owner's computer, a fight against three rushers still stays
  well under the 16.7 ms that 60 frames per second need. Check: measured as in M-0005
- P6: The character is easy to follow in a crowd, and the outline doesn't distract.
  Check: owner plays it

## Plan

The outline belongs to the look of the picture (`scenes/pixel_look/`), so every scene
that shows the player gets it, the test room and the concepts included. The likely way:
draw the players alone into a second small picture, and let the outline shader compare
its depth with the world's. Where the world is nearer, the player's edge is lit.
Faded things don't count as nearer in that comparison, so `SeeThrough` has to say when
one of them covers the player.

If only a part of the character is hidden, only that part is outlined. That keeps the
picture calm in a fight. The colour is picked while building, to stand out from the
rushers' red and from the forest and the cave, and the owner judges it in P6.

Files: `scenes/pixel_look/`, `scenes/camera/see_through.gd`, `scenes/player/player.tscn`
and both design notes, `pixelated-look` and `camera-and-controls`. Pull request 24
(M-0008) changes the second note too, so this is built on top of it once it is merged.

Open question for the owner: should the outline also show behind scenery that has
faded, where the character is already visible through it?

- A: Yes, behind everything. One signal that always means "you are behind something".
- B: No, only behind what stays solid, such as enemies. A calmer picture in the forest.

Recommended: A, and P3 is written for it.

Project skills to read first: `godot-shaders`, `shader-programming`.

## State

- Done: drafted. Nothing is built.
- Next: the owner accepts the mission and answers the open question.
- Tried and rejected: nothing.
