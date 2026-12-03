#!/bin/sh
# Banana Player, from the Ports list (EmulationStation or banana-ui). It
# shows the film on the top panel and its controls on the bottom one: under
# Sway, the RG DS's Sway configuration puts the controls window there; on
# KMS it finds the top panel by its connector, DSI-2.
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/banana-player"
log="${XDG_CONFIG_HOME:-$HOME/.config}/banana-player/log.txt"
[ -f "$log" ] && mv -f "$log" "${log%.txt}.prev.txt"
exec /usr/bin/banana-player "$@" > "$log" 2>&1
