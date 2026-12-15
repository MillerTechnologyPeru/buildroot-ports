#!/usr/bin/env python3
"""Renders an installed SVG icon theme to PNG.

    render-icons.py [--rsvg-convert PATH] [--jobs N] SOURCE DESTINATION

SOURCE is the theme as it installs: one directory of drawings for each
context and size (apps/48, status/symbolic, ...), each drawn to be shown at
that size, and an index that may call them scalable. DESTINATION gets the
same icons as PNG files, each drawn at the size its directory was made for,
once at a pixel to the point (apps/48) and once at two (apps@2x/48), and
an index that names each directory's size and scale, so an icon is looked
up as it was before.

The symbolic icons are drawn once for every size. They are rendered at
SYMBOLIC_SIZES, into symbolic-16, symbolic-24 and so on. A theme may draw
its other icons once too (apps/scalable): those are rendered at
SCALABLE_SIZES, from the least size the index shows them at.

Icons that are links to others stay links, to the PNG of the icon they
named. Where that icon isn't rendered, the link's own drawing is. Meson
installs a link as a copy of the file, so drawings that are the same file
are rendered once too, and the others linked to it.
"""

import argparse
import concurrent.futures
import configparser
import hashlib
import os
import subprocess
import sys

SCALES = (1, 2)
SYMBOLIC_SIZES = (16, 24, 32, 48)
SCALABLE_SIZES = (16, 24, 32, 48, 64, 128)


def read_index(source):
    index = configparser.RawConfigParser(strict=False, interpolation=None)
    index.optionxform = str
    index.read(os.path.join(source, "index.theme"))
    return index


def directories(index):
    """The theme's directories of drawings, as its index lists them:
    (folder, size directory, sizes it is rendered at, context). The
    directories for more pixels to the point are links to the same
    drawings, and are left out."""
    found = []
    names = index.get("Icon Theme", "Directories", fallback="").split(",")
    for directory in (name.strip() for name in names):
        if not directory or "/" not in directory:
            continue
        folder, name = directory.split("/", 1)
        if "@" in folder or not index.has_section(directory):
            continue
        context = index.get(directory, "Context", fallback="")
        if name == "symbolic":
            found.append((folder, name, SYMBOLIC_SIZES, context))
        elif name == "scalable":
            least = index.getint(directory, "MinSize", fallback=0)
            sizes = tuple(size for size in SCALABLE_SIZES if size >= least)
            found.append((folder, name, sizes, context))
        elif name.isdigit():
            found.append((folder, name, (int(name),), context))
    return found


def output_directory(context, name, size, scale):
    folder = context if scale == 1 else "%s@%dx" % (context, scale)
    leaf = str(size) if name.isdigit() else "%s-%d" % (name, size)
    return os.path.join(folder, leaf)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--rsvg-convert", default="rsvg-convert")
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 1)
    parser.add_argument("source")
    parser.add_argument("destination")
    arguments = parser.parse_args()
    source = os.path.abspath(arguments.source)
    destination = os.path.abspath(arguments.destination)

    renders = []  # (svg, png, pixels)
    copies = []  # (png, png of the same drawing)
    by_content = {}  # (digest, pixels): png
    links = []  # (png, svg it names, png that svg becomes, pixels)
    entries = []  # (directory, size, scale, context)
    index = read_index(source)
    for context, name, sizes, context_name in directories(index):
        folder = os.path.join(source, context, name)
        if not os.path.isdir(folder):
            continue
        for size in sizes:
            for scale in SCALES:
                directory = output_directory(context, name, size, scale)
                os.makedirs(os.path.join(destination, directory), exist_ok=True)
                entries.append((directory, size, scale, context_name))
                for file in sorted(os.listdir(folder)):
                    if not file.endswith(".svg"):
                        continue
                    svg = os.path.join(folder, file)
                    png = os.path.join(destination, directory, file[:-4] + ".png")
                    pixels = size * scale
                    if os.path.islink(svg):
                        target = os.path.normpath(
                            os.path.join(folder, os.readlink(svg)))
                        links.append((png, svg, target, pixels))
                    else:
                        with open(svg, "rb") as drawing:
                            digest = hashlib.sha256(drawing.read()).digest()
                        same = by_content.get((digest, pixels))
                        if same:
                            copies.append((png, same))
                        else:
                            by_content[(digest, pixels)] = png
                            renders.append((svg, png, pixels))

    # Where each drawing's PNG goes, at each number of pixels, so a link
    # finds the PNG of the drawing it names.
    rendered = {}
    for svg, png, pixels in renders:
        rendered[(os.path.realpath(svg), pixels)] = png
    linked = 0
    for png, same in copies:
        os.symlink(os.path.relpath(same, os.path.dirname(png)), png)
        linked += 1
    for png, svg, target, pixels in links:
        target_png = rendered.get((os.path.realpath(target), pixels))
        if target_png:
            linked += 1
            os.symlink(os.path.relpath(target_png, os.path.dirname(png)), png)
        else:
            # A link to an icon at a size it isn't drawn at, or outside the
            # theme: its own drawing, rendered.
            renders.append((os.path.realpath(svg), png, pixels))

    def render(job):
        svg, png, pixels = job
        result = subprocess.run(
            [arguments.rsvg_convert, "--width", str(pixels),
             "--height", str(pixels), "--keep-aspect-ratio",
             "--format", "png", "--output", png, svg],
            capture_output=True, text=True)
        if result.returncode != 0:
            return "%s: %s" % (svg, result.stderr.strip())
        return None

    with concurrent.futures.ThreadPoolExecutor(max(arguments.jobs, 1)) as pool:
        failures = [message for message in pool.map(render, renders) if message]
    for message in failures:
        print("render-icons: " + message, file=sys.stderr)
    if failures:
        return 1

    # The index: the source's header, with the PNG directories in place of
    # the scalable ones.
    header = dict(index["Icon Theme"]) if index.has_section("Icon Theme") else {}
    header.pop("ScaledDirectories", None)
    header["Directories"] = ",".join(entry[0] for entry in entries)
    with open(os.path.join(destination, "index.theme"), "w") as file:
        file.write("[Icon Theme]\n")
        for key, value in header.items():
            file.write("%s=%s\n" % (key, value))
        for directory, size, scale, context in entries:
            file.write("\n[%s]\nSize=%d\n" % (directory, size))
            if scale != 1:
                file.write("Scale=%d\n" % scale)
            file.write("Context=%s\nType=Fixed\n" % context)

    print("render-icons: %d icons rendered, %d linked, in %d directories"
          % (len(renders), linked, len(entries)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
