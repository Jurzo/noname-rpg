# D-0008: What happens to a saved open world when the game changes?

Status: open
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

None yet.
