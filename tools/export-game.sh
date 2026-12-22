#!/bin/bash
# Builds the game for Windows and Linux into build/<system>/ and packs each into a zip file.
# It needs Godot 4.7.2 with its export templates, Rust with the target x86_64-pc-windows-gnu, and
# mingw-w64 (tools/setup.sh). Usage: tools/export-game.sh [windows] [linux]
set -euo pipefail
cd "$(dirname "$0")/.."
systems=("$@")
[ ${#systems[@]} -eq 0 ] && systems=(windows linux)
godot="${GODOT:-godot}"
for s in "${systems[@]}"; do
	out="build/$s/UndermineTime"
	rm -rf "build/$s"
	mkdir -p "$out"
	if [ "$s" = windows ]; then
		cargo build --locked --release -p godot-bridge -p server --target x86_64-pc-windows-gnu
		mkdir -p target/release
		cp target/x86_64-pc-windows-gnu/release/godot_bridge.dll target/release/
		"$godot" --headless --path godot --export-release Windows "$PWD/$out/UndermineTime.exe"
		cp target/x86_64-pc-windows-gnu/release/godot_bridge.dll "$out/"
		cp target/x86_64-pc-windows-gnu/release/server.exe "$out/undermine-server.exe"
	else
		cargo build --locked --release -p godot-bridge -p server
		"$godot" --headless --path godot --export-release Linux "$PWD/$out/UndermineTime.x86_64"
		cp target/release/libgodot_bridge.so "$out/"
		cp target/release/server "$out/undermine-server"
	fi
	cp docs/how-to-play.md "$out/HOW-TO-PLAY.txt"
	(cd "build/$s" && zip -qr "../UndermineTime-$s.zip" UndermineTime)
	ls -l "build/UndermineTime-$s.zip"
done
