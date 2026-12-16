#!/bin/sh
# Has GNOME's wallpapers be pictures that every program reads.
#
#     render-backgrounds.sh HOST_BIN PICTURES PROPERTIES
#
# PICTURES is where they're installed. The JPEG XL ones, the drawings, and the
# PNGs that are photos in size, which take long to show small, become JPEGs of the same size and name, less the ending, and the lists in
# PROPERTIES, which GNOME's Settings reads, name those.

set -eu

bin=$1
pictures=$2
properties=$3

quality=80
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

to_jpeg() {
	"$bin/djxl" --quiet -q "$quality" "$@"
}

for file in "$pictures"/*.jxl; do
	[ -e "$file" ] || continue
	to_jpeg --color_space=RGB_D65_SRG_Rel_SRG "$file" "${file%.jxl}.jpg"
	rm "$file"
done

# djxl is what writes JPEGs here, so a drawing goes by way of JPEG XL,
# losslessly.
for file in "$pictures"/*.svg "$pictures"/*.png; do
	[ -e "$file" ] || continue
	case $file in
	*.svg) "$bin/rsvg-convert" "$file" -o "$work/drawing.png" ;;
	# The least of them repeats a pattern of a few pixels, which a JPEG blurs.
	*) [ "$(wc -c < "$file")" -gt 100000 ] || continue
		cp "$file" "$work/drawing.png" ;;
	esac
	"$bin/cjxl" --quiet -d 0 -e 1 "$work/drawing.png" "$work/drawing.jxl"
	to_jpeg "$work/drawing.jxl" "${file%.*}.jpg"
	rm "$file"
done

for file in "$pictures"/*.jpg; do
	name=$(basename "$file" .jpg)
	sed -i "s,/$name\.[a-z]*<,/$name.jpg<," "$properties"/*.xml
done
