# Checks of the client

`godot --path godot -- --test <run> <folder>` drives the program without a person. It prints `ok` or `FAILED` for each check, writes pictures into the folder, and ends with exit code 1 if a check failed. The runs are in `godot/scripts/test_run.gd`.

| Run | What it uses |
|---|---|
| `pages` | Every page of the main menu |
| `watch` | A match in which the computer also plays the seat of the person |
| `look` | One picture of a grown city |
| `play` | Selection, build card, placing a tower, a tunnel, all windows, saving, a rewind |
| `spy` | Making a spy, drawing and saving a charge on three levels, placing it, the explosion, walls, a view below the surface |
| `restore` | Opening the newest saved match (run `play` before it) |
| `host` and `guest` | Two programs in one match over TCP, started at the same time |

A machine without a screen runs them under `xvfb-run` with `--rendering-driver opengl3 --audio-driver Dummy`.
