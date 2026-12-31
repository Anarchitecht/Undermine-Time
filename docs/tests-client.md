# Checks of the client

`godot --path godot -- --test <run> <folder>` drives the program without a person. It prints `ok` or `FAILED` for each check, writes pictures into the folder, and ends with exit code 1 if a check failed. The runs are in `godot/scripts/test_run.gd`.

| Run | What it uses |
|---|---|
| `pages` | Every page of the main menu, opened by real clicks and left with Escape; no page is larger than the window; keys change places |
| `interface` | A match with real events of the mouse and the keyboard (uses the match of `bench`): buttons held over many frames of the server, queue, rally point, box, groups, level keys, the column of levels and the side view, orders through the card, a wrong target, double click, facts beside the mouse, small map, menu, settings, the page of the end; no panel covers another |
| `again` | Two matches one after the other (uses the match of `bench`): nothing of the first stays, the menu and the way out work while a saved match is computed, the view stays during a rewind |
| `watch` | A match in which the computer also plays the seat of the person |
| `look` | One picture of a grown city |
| `spaces` | The tubes of a grown city cross free cells, and no structure reaches over its cells; every combining center has six spaces, three of them open before the research; pictures of the spaces around a combining center. `fit` checks the structures alone; with `TURNS=1` it prints the size at which each fits, for the table `LOT` in `godot/scripts/art.gd` |
| `levels` | Two tunnels that cross under a city at the levels -2 and -5, dug by workers; people walk in them and the space around them is lit; the city above a cut is seen through; pictures from the surface, of three levels and of every style |
| `army` | In the prepared world of the lesson "Soldiers": 9 soldiers take the formations L and cross after a right click, and "Best merge" joins soldiers against an enemy unit in sight |
| `rocks` | In a prepared world: stone, metal ore and crystals on the surface, as a cliff, in a pit and around a tunnel, each painted and as solid shapes, for pictures |
| `research` | The research tree: every item has a place, a picture and what it needs before it; the line of text under the tree; a click that orders and a second that takes back; a university at work, and its look |
| `monument` | A time tower stands on 19 cells (`fit` checks that it stays on them at every stage) and is as high as the crystals in it demand; its ruins show crystals; pictures of the tower, of its ruins and of crystals in the ground |
| `guide` | The arrival by glider with keys and a right click, the landing, and the steps shown to a new player |
| `nature` | Every known tree and bush is drawn; pictures of a forest near and far, and of water |
| `effects` | An explosion and its pieces, water, the three levels of graphics (uses the match of `bench`) |
| `bench` | The time of a picture in five views of one saved match that stands still, with stone, metal and crystals painted and as solid shapes. The first start plays and keeps the match (`user://bench.match`); later starts measure it. Two versions are compared on the same machine, in turn, with nothing else running |
| `gallery` | Every structure, thing and figure in rows, building sites, damage, and 8 moments of every movement, for pictures; the number of triangles of each |
| `person` | Nothing by itself: it carries out the steps that somebody writes into `steps.txt` in the folder while the program runs (keys, clicks, pictures, the words on the screen; the list is at the top of `godot/scripts/person.gd`), and answers in `done.txt`. For playing a whole match with nothing but what the screen shows |
| `play` | Selection, build card, placing a tower, a tunnel, all windows, saving, a rewind |
| `spy` | Making a spy, drawing and saving a charge on three levels, placing it, the explosion, walls, a view below the surface |
| `restore` | Opening the newest saved match (run `play` before it) |
| `sound` | Every computed sound and 7 parts of music, by numbers: peak, loudness, offset, ends, joints of loops. Writes them into the folder as WAV files. It judges no sound by ear |
| `practice` | Every lesson of the practice solved with real events of the mouse and the keyboard, with a picture of each instruction; `LESSON` (for example `dig`) chooses one lesson |
| `sound_match` | The mixture of a match: silence at volume 0, distance, left and right, the number of voices, clipping, the depth, the music of a fight, the volumes in the menu, script time |
| `host` and `guest` | Two programs in one match over TCP, started at the same time; the guest finds the match in the own network |
| `watch_saved` | The newest saved match as a recording (run `play` before it) |

The environment variables `SIZE` (for example `1280x720`) and `TEXT` (for example `1.3`, the size of the text) change the window of every run.

In `play` and `spy` the computer builds the city first, and the check goes on as soon as the city has what it needs.

A machine without a screen runs them under `xvfb-run` with `--rendering-driver opengl3 --audio-driver Dummy`.

The workflow `.github/workflows/game.yml` packs the game for Windows and Linux after every push to `main` and runs `guide`, `pages`, `look` and `nature` with the Windows program on a Windows machine of GitHub. Its results, `UndermineTime-windows`, `UndermineTime-linux` and `pictures-windows`, are on the page of the run under "Artifacts" for 30 days.
