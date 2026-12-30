# D-0008: What happens to a saved open world when the game changes?

Status: answered
Mission: M-0015

## Options

- A: The save holds the finished world: where everything stands and what is gone. A new
  version of the game can't change it. Saves are bigger.
- B: The save holds the seed and the list of changes. Small, but a changed generator
  makes a different world, and the changes no longer fit it.
- C: Like B, but a world from an older version is closed when the game loads. Simple,
  but the player loses the world, and what lies in it, at every such update.

Costly to change once there are saves worth keeping.

Recommended: A, because the generator will change often during development, and the
player's world should survive that. The seed is saved too, to repeat problems.

## Answer

@Jurzo, in chat on 2026-12-30: none of the three. "If an update makes
backward-incompatible changes to the worlds, they are rebuilt on launch". So the save holds
the seed and the changes, as in B, and other updates leave open worlds alone. What happens
to what lies in a rebuilt world is D-0010.
