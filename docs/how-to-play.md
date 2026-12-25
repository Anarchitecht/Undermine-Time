# Undermine Time: how to start

Windows: unpack the whole folder, then start `UndermineTime.exe`. The file `godot_bridge.dll` must stay beside it. Windows shows a warning because the program carries no signature: click "More info", then "Run anyway".

Linux: unpack the folder and start `UndermineTime.x86_64`. The file `libgodot_bridge.so` must stay beside it.

The game needs a graphics card with OpenGL 3.3.

"Play against the computer" starts a match on your computer. "Practice" offers 8 short lessons in which you try each part of the game yourself. "How to play" in the main menu explains the first ten minutes, the views under the ground, the charge designs and the keys.

## Playing with others

One player chooses "open a match", the others choose "join a match" and enter the address of the first player. In the same network the address on the waiting page works at once. Over the internet, the router of the first player must forward TCP port 24710 to that computer. The connection is not encrypted.

`undermine-server` runs a match without a picture: `undermine-server <port> <map number> <map size> <speed in tenths> <seat> <seat> …`, where a seat is 0 for a person and 1 to 3 for a computer player.
