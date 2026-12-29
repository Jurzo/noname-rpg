# noname-rpg

A Godot 4.8 project, developed mainly with AI agents. So far it holds
one test room to walk around in.

1. Install [Godot 4.8](https://godotengine.org/download) (the standard build)
   and Python 3.
2. Put the path of the Godot executable in a file named `.godot-bin`, or have
   `godot` on PATH. On Windows, use the `_console.exe`.
3. Run `python tools/check.py`.

To play, open `project.godot` in Godot and press F5:

| | Keyboard and mouse | Controller |
| --- | --- | --- |
| Move | W A S D | Left stick |
| Aim | Mouse | Right stick |
| Turn the camera | Q, E | Shoulder buttons |

To edit the game, open `project.godot` in Godot. The rules for working here are
in [AGENTS.md](AGENTS.md).
