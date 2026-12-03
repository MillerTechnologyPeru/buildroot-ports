#!/bin/sh
# Stardew Valley, the 1.5.6 compatibility build, on the system's Mono.
# Saves stay in ~/.config/StardewValley, where the game keeps them.

dir=/usr/share/stardewvalley

export MONOGAME_PATCH="$dir/dlls/StardewPatches.dll"
export MONO_PATH="$dir/dlls:$dir"
export LD_LIBRARY_PATH="/usr/lib/stardewvalley${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

cd "$dir/gamedata" || exit 1
if [ -f "Stardew Valley.exe" ]; then
	game="Stardew Valley.exe"
else
	game=StardewValley.exe
fi

mkdir -p "$HOME/.config/StardewValley"
exec mono ../SVLoader.exe "$game" > "$HOME/.config/StardewValley/log.txt" 2>&1
