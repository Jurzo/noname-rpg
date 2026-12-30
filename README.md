# noname-rpg

A Godot 4.8 project, developed mainly with AI agents. So far it holds
a forest with three fights, a sword, a bow and a staff.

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
| Light and heavy attack | Left and right mouse button | Right and left trigger |
| Dodge | Space | A |
| Sword, bow, staff | 1, 2, 3 or the mouse wheel | Y |
| Start over | R | Back |

The room that fights are tried out in is `scenes/test_room/room_fight.tscn`. Open it and
press F6.

To edit the game, open `project.godot` in Godot. The rules for working here are
in [AGENTS.md](AGENTS.md).
