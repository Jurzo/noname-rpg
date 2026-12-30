# M-0009: Outline the player when hidden

Status: done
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

The player's meshes carry one more material, `hidden_outline.tres`. It marks where the
character is, then draws the character four more times, one pixel to each side, only
outside of the marked place and only where something is in front. Faded things leave no
depth behind, so `SeeThrough` gives them a material that does nothing but that. Every
scene with a player gets it, the test room and the concepts included.

If only a part of the character is hidden, only that part is outlined. That keeps the
picture calm in a fight.

Files: `scenes/pixel_look/`, `scenes/camera/see_through.gd`, `scenes/player/` and the
design note `pixelated-look`. The note `camera-and-controls` stays as it is, because
pull request 24 (M-0008) changes it.

Project skills to read first: `godot-shaders`, `shader-programming`.

## State

- Done: accepted by @Jurzo in chat on 2026-12-30: "I accept the mission. The outline
  should always show even if the foreground is faded". Built, with tests for what can
  be tested without a graphics card.
- Compared with `main` pixel by pixel in 10 places at 1920x1080: in the test room only
  the line differs, and in plain view nothing does. In the forest the fade is the same;
  one picture with faded scenery differs in 15 more pixels of the small picture, and one
  without in 42. Those change between runs too: the portal's swirl moves.
- Measured on the owner's computer (RTX 3090) in a constant fight with three rushers at
  1920x1080, without a frame limit: 0.5 ms per frame on average, 1.1 ms for 999 frames
  in 1000, and 5.4 ms at most. 60 frames per second need 16.7 ms.
- Choices the mission didn't settle, for the owner to judge: the colour, a pale ice
  blue; and a defeated character has no line, because it lies partly in the floor.
- Known limits: one player hiding another gets no line. `SeeThrough` still fades things
  for one player only, as before.
- The owner on 2026-12-30, after getting the pictures, the recording and how to play it:
  "outline in 26 looks ok as well" (P6).
- The agent review found nothing that must be fixed. When a dodge leans the head into
  something solid, the part inside it gets the line too.
- The owner approved the merge of pull request 26 in chat on 2026-12-30, once its review
  passed. It has.
- Tried and rejected: a second picture of the players alone, which was the first plan.
  Marking them in the same picture needs no second camera.
