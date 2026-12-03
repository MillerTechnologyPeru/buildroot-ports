#!/bin/bash
# Build a port into a multi-architecture AppRuntime bundle:
#
#     util/make-app-bundle.sh ccleste
#     util/make-app-bundle.sh ccleste --arch "arm64 x86_64" --pack
#
# The bundle format is PureSwift/AppRuntime's (Documentation/BundleFormat.md):
# a <id>.app directory holding manifest.json, bin/<arch>/<executable>, the
# architecture-independent resources/, and a run.sh that picks an architecture
# and execs. Bundles are user content - they live on the data partition and
# survive A/B updates, so a port needs no image rebuild.
#
# Two ways to build a port, chosen by the recipe's APP_MODE:
#
#   clang     (default) one clang cross-compiles the port against the Swift SDK
#             sysroots. Fast, runs on macOS, and needs every library the port
#             links to be in the sysroot already. Right for an SDL game.
#
#   buildroot the port is a Buildroot package (APP_PACKAGE); Buildroot builds it
#             and its dependencies per architecture, and the bundle picks up the
#             packages the image's frontend-independent baseline does NOT ship -
#             so a GTK app can carry the GNOME stack an EmulationStation image
#             lacks. Needs Linux and a Buildroot tree per architecture, and the
#             first build of one is measured in hours.
#
# The clang path is described below; for the buildroot path see the section
# further down.
#
# No cross-toolchain is built in clang mode. One clang cross-compiles every target, driven
# with --target/--sysroot/-fuse-ld=lld against the Swift Linux SDK sysroots,
# which carry the folded cross-gcc (crt objects, libgcc) clang discovers from
# the sysroot alone - the same mechanism swift-linux's
# util/make-cmake-toolchain.sh relies on. clang/lld come from the host Swift
# toolchain; the SDK bundle itself ships no compilers.
#
# Getting a bundle onto a device: copy the .squashfs to /data/apps, where the
# frontend's Apps group picks it up and es-launch loop-mounts it and runs
# run.sh. Two things to know before relying on that:
#   - Only the EmulationStation frontend enables CONFIG_SQUASHFS/_ZSTD and the
#     loop device (see the emulationstation package's config fixups), so a
#     GNOME/XFCE/gmenu2x image cannot mount a bundle at all.
#   - The Ports group accepts only .sh - /data/apps is the place for bundles.
#   - The on-device mksquashfs is gzip-only (BR2_PACKAGE_SQUASHFS with no
#     compressor suboptions), so zstd bundles have to be built on a host.
#
# Usage:
#   util/make-app-bundle.sh <recipe> [--arch "a b"] [--sdk N] [--out DIR] [--pack]
#
#   <recipe>   a package name (e.g. ccleste), whose recipe is read from
#              package/<category>/<name>/<name>.bundle.sh, or a path to one.
#   --arch     architectures to build (default: arm64 x86_64 armv7 i386).
#              Each is skipped with a warning if the SDK has no sysroot for it,
#              so a single-arch bundle from a single-arch SDK still works.
#   --sdk      Swift SDK bundle name in ~/.swiftpm/swift-sdks, or a path to an
#              .artifactbundle (default: swift-linux, the combined all-arch one).
#   --out      output directory (default: output/apps).
#   --swift-linux DIR  the swift-linux checkout whose fragments define the
#              baseline (buildroot mode only; default: this tree's parent).
#   --buildroot DIR    Buildroot checkout (default: <swift-linux>/buildroot).
#   --br-output DIR    where the per-arch Buildroot trees go (default:
#              <swift-linux>/output). Two per architecture: bundle-<arch>
#              builds the package, bundle-<arch>-baseline is only configured.
#   --mode M   build the recipe this way (clang or buildroot), overriding its
#              APP_MODE. In buildroot mode APP_PACKAGE defaults to the recipe's
#              name, so any port with a Buildroot package can be bundled.
#   --br-tree DIR      the Buildroot tree to build in (buildroot mode, one
#              architecture), instead of <br-output>/bundle-<arch>; the
#              baseline is configured beside it, in DIR-baseline. CI passes a
#              tree seeded from the toolchain release, so only the package
#              and its dependencies compile.
#   --merge    the arguments are bundle directories (<id>.app) built for
#              different architectures, e.g. by separate CI jobs: they are
#              combined into <out>/<id>.app, and packed with --pack.
#   --pack     also pack the bundle into a self-executing squashfs image,
#              <id>.app.squashfs (format section 7.2): a shell header in its
#              first 4096 bytes and the filesystem after it, so it runs from a
#              shell like an AppImage and mounts in the frontend's Apps group,
#              whose es-squashfs looks for the header and mounts past it.
set -eu

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

RECIPE=""; ARCHES=""; SDK="swift-linux"; OUT=""; PACK=0
SWIFT_LINUX=""; BUILDROOT_DIR=""; BR_OUTPUT=""
MODE=""; BR_TREE=""; MERGE=0; MERGE_DIRS=""
while [ $# -gt 0 ]; do
	case "$1" in
		--mode) MODE="$2"; shift 2 ;;
		--br-tree) BR_TREE="$2"; shift 2 ;;
		--merge) MERGE=1; shift ;;
		--arch) ARCHES="$2"; shift 2 ;;
		--sdk) SDK="$2"; shift 2 ;;
		--out) OUT="$2"; shift 2 ;;
		--pack) PACK=1; shift ;;
		--swift-linux) SWIFT_LINUX="$2"; shift 2 ;;
		--buildroot) BUILDROOT_DIR="$2"; shift 2 ;;
		--br-output) BR_OUTPUT="$2"; shift 2 ;;
		-h|--help) grep '^#' "$0" | sed 's/^# \?//'; exit 0 ;;
		-*) echo "unknown arg: $1" >&2; exit 1 ;;
		*) if [ "$MERGE" = 1 ]; then
			MERGE_DIRS="$MERGE_DIRS
$1"
		   else
			[ -z "$RECIPE" ] || { echo "error: one recipe at a time" >&2; exit 1; }
			RECIPE="$1"
		   fi
		   shift ;;
	esac
done

OUT="${OUT:-$REPO_DIR/output/apps}"
command -v jq >/dev/null || { echo "error: jq is required" >&2; exit 1; }

# Architectures in the manifest's order, best first: the launcher takes the
# first it can run, so a native slot precedes one needing a translator.
# ppc is this distribution's addition to the format's list, for the
# PowerPC Macs.
ARCH_ORDER="arm64 x86_64 armv7 i386 ppc"

# pack_bundle <bundle-dir> <image>
# The self-executing image of format section 7.2: mksquashfs at offset 4096,
# then a #!/bin/sh header written over the zeroed start. The header mounts
# the image (es-squashfs on this distribution, else squashfuse, else a loop
# mount as root) and runs its run.sh.
pack_bundle() {
	_b="$1"; _img="$2"
	command -v mksquashfs >/dev/null 2>&1 ||
		{ echo "warning: mksquashfs not found; bundle directory is complete" >&2; return 0; }
	rm -f "$_img"
	echo "==> Packing $_img"
	# zstd: the kernel mounts it (CONFIG_SQUASHFS_ZSTD, enabled with the
	# frontend) and it beats gzip on both size and decompression.
	# -no-xattrs: a macOS host tags files with com.apple.provenance, which
	# has no meaning on the device and which mksquashfs warns about.
	mksquashfs "$_b" "$_img" -comp zstd -all-root -noappend -no-xattrs -quiet -offset 4096
	_hdr="$(mktemp)"
	cat > "$_hdr" <<'HEADER'
#!/bin/sh
# Self-executing AppRuntime bundle: a squashfs image starting at byte 4096,
# behind this header. Mounts itself read-only and runs the bundle's run.sh.
set -u
self=$(readlink -f "$0") || exit 1
name=$(basename "$self" .squashfs)
if [ -x /usr/bin/es-squashfs ]; then
	dir=/run/es-squash/self-$$-${name}
	/usr/bin/es-squashfs mount "$self" "$dir" || exit 1
	trap '/usr/bin/es-squashfs umount "$dir"' EXIT INT TERM
elif command -v squashfuse >/dev/null 2>&1; then
	dir=$(mktemp -d "${TMPDIR:-/tmp}/${name}.XXXXXX") || exit 1
	squashfuse -o offset=4096 "$self" "$dir" || { rmdir "$dir"; exit 1; }
	trap 'fusermount -u "$dir" 2>/dev/null || umount "$dir"; rmdir "$dir"' EXIT INT TERM
elif [ "$(id -u)" = 0 ]; then
	dir=$(mktemp -d "${TMPDIR:-/tmp}/${name}.XXXXXX") || exit 1
	mount -t squashfs -o loop,ro,offset=4096 "$self" "$dir" || { rmdir "$dir"; exit 1; }
	trap 'umount "$dir"; rmdir "$dir"' EXIT INT TERM
else
	echo "$name: cannot mount myself: no es-squashfs or squashfuse, and not root" >&2
	exit 1
fi
"$dir/run.sh" "$@"
status=$?
exit $status
HEADER
	_size=$(wc -c < "$_hdr")
	[ "$_size" -lt 4096 ] || { echo "error: self-mount header is $_size bytes, over 4096" >&2; rm -f "$_hdr"; return 1; }
	dd if="$_hdr" of="$_img" conv=notrunc status=none
	rm -f "$_hdr"
	chmod 755 "$_img"
}

# --merge: per-architecture bundles of the same app into one. Their
# resources and run.sh are the same; bin/, lib/ and prefix/ are per
# architecture and are unioned, and the manifest lists every architecture.
if [ "$MERGE" = 1 ]; then
	first=""; id=""
	printf '%s\n' "$MERGE_DIRS" | sed '/^$/d' > "${TMPDIR:-/tmp}/merge.$$"
	while IFS= read -r d; do
		[ -f "$d/manifest.json" ] || { echo "error: $d has no manifest.json" >&2; exit 1; }
		did=$(jq -r .id "$d/manifest.json")
		if [ -z "$first" ]; then
			first="$d"; id="$did"
			rm -rf "$OUT/$id.app"; mkdir -p "$OUT/$id.app"
		fi
		[ "$did" = "$id" ] || { echo "error: $d is $did, not $id" >&2; exit 1; }
		echo "==> merging $d ($(jq -r '.architectures | join(" ")' "$d/manifest.json"))"
		cp -a "$d/." "$OUT/$id.app/"
	done < "${TMPDIR:-/tmp}/merge.$$"
	rm -f "${TMPDIR:-/tmp}/merge.$$"
	[ -n "$id" ] || { echo "error: --merge given no bundles" >&2; exit 1; }
	have=""
	for a in $ARCH_ORDER; do
		[ -e "$OUT/$id.app/bin/$a" ] && have="$have $a"
	done
	jq --argjson a "$(printf '%s\n' $have | jq -R . | jq -s .)" '.architectures = $a' \
		"$first/manifest.json" > "$OUT/$id.app/manifest.json"
	echo "architectures:$have"
	[ "$PACK" = 1 ] && pack_bundle "$OUT/$id.app" "$OUT/$id.app.squashfs"
	echo "bundle    : $OUT/$id.app"
	exit 0
fi

[ -n "$RECIPE" ] || { echo "error: no recipe given (try: $(basename "$0") ccleste)" >&2; exit 1; }
ARCHES="${ARCHES:-arm64 x86_64 armv7 i386}"

# The triples the SDK bundles are keyed by (util/make-swift-sdk.sh).
triple_for_arch() {
	case "$1" in
		arm64|aarch64) echo "aarch64-unknown-linux-gnu" ;;
		x86_64|amd64)  echo "x86_64-unknown-linux-gnu" ;;
		armv7|arm)     echo "armv7-unknown-linux-gnueabihf" ;;
		i386|i686)     echo "i686-unknown-linux-gnu" ;;
		ppc|powerpc)   echo "powerpc-unknown-linux-gnu" ;;
		*) return 1 ;;
	esac
}

setup_clang() {
# clang from PATH, or next to swiftc (Swift toolchains ship clang and lld).
CLANG="${CLANG:-$(command -v clang || true)}"
if [ -z "$CLANG" ] && command -v swiftc >/dev/null; then
	c="$(dirname "$(command -v swiftc)")/clang"
	[ -x "$c" ] && CLANG="$c"
fi
[ -n "$CLANG" ] || { echo "error: clang not found (install a Swift toolchain or LLVM)" >&2; exit 1; }
# C++ recipes (a CMake game, say) need the matching driver, not a clang++ that
# happens to be first on PATH from some other toolchain.
CLANGXX="${CLANG}++"
[ -x "$CLANGXX" ] || CLANGXX="$(dirname "$CLANG")/clang++"

# Strip with LLVM's tools: the host may be macOS, whose strip cannot touch an
# ELF file. Silently leaving binaries unstripped would triple the bundle, so
# this reports what it found rather than swallowing a failure.
STRIP=""
for s in "$(dirname "$CLANG")/llvm-strip" "$(dirname "$CLANG")/llvm-objcopy" \
         "$(command -v llvm-strip || true)" "$(command -v llvm-objcopy || true)"; do
	[ -n "$s" ] && [ -x "$s" ] && { STRIP="$s"; break; }
done
strip_elf() {
	case "$STRIP" in
		"") return 0 ;;
		*llvm-objcopy) "$STRIP" --strip-all "$1" ;;
		*) "$STRIP" "$1" ;;
	esac
}

BUNDLE_ROOT="$SDK"
[ -d "$BUNDLE_ROOT" ] || BUNDLE_ROOT="$HOME/.swiftpm/swift-sdks/$SDK"
[ -d "$BUNDLE_ROOT" ] || BUNDLE_ROOT="$HOME/.swiftpm/swift-sdks/$SDK.artifactbundle"
[ -d "$BUNDLE_ROOT" ] || { echo "error: SDK bundle not found: $SDK" >&2; exit 1; }
SDK_JSON="$(find "$BUNDLE_ROOT" -maxdepth 2 -name swift-sdk.json | head -1)"
[ -n "$SDK_JSON" ] || { echo "error: no swift-sdk.json in $BUNDLE_ROOT" >&2; exit 1; }

# Resolve a triple's sysroot the way make-cmake-toolchain.sh does: portable
# bundles record it relative to swift-sdk.json, local ones absolute.
sysroot_for_triple() {
	rel=$(jq -r --arg t "$1" '.targetTriples[$t].sdkRootPath // empty' "$SDK_JSON")
	[ -n "$rel" ] || return 1
	case "$rel" in
		/*) echo "$rel" ;;
		*)  echo "$(cd "$(dirname "$SDK_JSON")/$rel" && pwd)" ;;
	esac
}
}

# A recipe defines the metadata and the per-architecture build, and lives with
# the rest of its package (package/<category>/<pkg>/<pkg>.bundle.sh) so a port's
# in-image and bundle forms sit side by side.
RECIPE_FILE="$RECIPE"
if [ ! -f "$RECIPE_FILE" ]; then
	RECIPE_FILE="$(find "$REPO_DIR/package" -mindepth 3 -maxdepth 3 \
		-name "$RECIPE.bundle.sh" 2>/dev/null | head -1)"
fi
if [ -z "$RECIPE_FILE" ] || [ ! -f "$RECIPE_FILE" ]; then
	echo "error: no recipe for '$RECIPE'; packages with one:" >&2
	find "$REPO_DIR/package" -mindepth 3 -maxdepth 3 -name '*.bundle.sh' 2>/dev/null |
		sed 's#.*/##; s#\.bundle\.sh$##' | sort | sed 's/^/  /' >&2
	exit 1
fi
APP_CAPABILITIES=""; APP_RUN_ENV=""; APP_MODE="clang"; APP_PACKAGE=""
# shellcheck source=/dev/null
. "$RECIPE_FILE"
[ -n "$MODE" ] && APP_MODE="$MODE"
if [ "$APP_MODE" = buildroot ] && [ -z "$APP_PACKAGE" ]; then
	APP_PACKAGE="$(basename "$RECIPE_FILE" .bundle.sh)"
fi
for v in APP_ID APP_NAME APP_DESCRIPTION APP_EXECUTABLE APP_VERSION APP_BUILD; do
	eval "[ -n \"\${$v:-}\" ]" || { echo "error: $RECIPE_FILE sets no $v" >&2; exit 1; }
done
case "$APP_MODE" in
	clang)
		command -v app_build >/dev/null ||
			{ echo "error: $RECIPE_FILE defines no app_build" >&2; exit 1; }
		setup_clang ;;
	buildroot)
		[ -n "$APP_PACKAGE" ] ||
			{ echo "error: $RECIPE_FILE sets APP_MODE=buildroot but no APP_PACKAGE" >&2; exit 1; }
		# Defaults derived from where this script sits: ports is a submodule of
		# swift-linux, whose generate-config.sh defines the baseline.
		SWIFT_LINUX="${SWIFT_LINUX:-$(cd "$REPO_DIR/.." && pwd)}"
		BUILDROOT_DIR="${BUILDROOT_DIR:-$SWIFT_LINUX/buildroot}"
		BR_OUTPUT="${BR_OUTPUT:-$SWIFT_LINUX/output}"
		for f in "$SWIFT_LINUX/generate-config.sh" "$BUILDROOT_DIR/Makefile"; do
			[ -f "$f" ] || { echo "error: buildroot mode needs $f" >&2; exit 1; }
		done
		# Buildroot does not build on macOS; say so here rather than 40 minutes in.
		[ "$(uname -s)" = Linux ] ||
			{ echo "error: buildroot mode needs Linux (use the CONTAINER=1 build environment)" >&2; exit 1; }
		if [ -n "$BR_TREE" ] && [ "$(echo $ARCHES | wc -w)" != 1 ]; then
			echo "error: --br-tree builds one architecture; give one with --arch" >&2; exit 1
		fi
		CLANG="<none, buildroot mode>"; STRIP="" ;;
	*) echo "error: unknown APP_MODE '$APP_MODE' (clang or buildroot)" >&2; exit 1 ;;
esac

# ---- buildroot mode ------------------------------------------------------
# Build the package for one architecture in a tree configured as "the image
# without its frontend, plus this package", then work out which packages that
# added over the frontend-independent baseline. Those - the app and everything
# it dragged in that no image is guaranteed to ship - are what the bundle
# carries. Everything the baseline already has is left out, per the format's
# rule against bundling a soname the rootfs provides.
#
# The two package sets come from "make show-info" on each configured tree, not
# from the defconfigs: Kconfig selects pull in packages nobody named, and
# show-info reports real package names (sdl2_mixer keeps its underscore, which
# a symbol-to-name guess would get wrong).
br_package_set() {
	make -C "$BUILDROOT_DIR" O="$1" show-info 2>/dev/null | jq -r 'keys[]' | LC_ALL=C sort
}

build_arch_buildroot() {
	arch="$1"
	wa="$WORK/$arch"; mkdir -p "$wa"
	O="${BR_TREE:-$BR_OUTPUT/bundle-$arch}"
	OB="$O-baseline"
	EXT="$SWIFT_LINUX/swift:$REPO_DIR:$SWIFT_LINUX/external"

	"$SWIFT_LINUX/generate-config.sh" --arch "$arch" --profile image \
		--frontend none -o "$wa/baseline.defconfig" >/dev/null
	sym="BR2_PACKAGE_$(printf '%s' "$APP_PACKAGE" | tr 'a-z-' 'A-Z_')"
	cp "$wa/baseline.defconfig" "$wa/app.defconfig"
	printf '%s=y\n' "$sym" >> "$wa/app.defconfig"

	# The baseline tree is configured but never built - only its package list
	# is wanted.
	echo "    configuring baseline"
	make -C "$BUILDROOT_DIR" O="$OB" BR2_EXTERNAL="$EXT" \
		BR2_DEFCONFIG="$wa/baseline.defconfig" defconfig >/dev/null
	echo "    configuring $APP_PACKAGE"
	make -C "$BUILDROOT_DIR" O="$O" BR2_EXTERNAL="$EXT" \
		BR2_DEFCONFIG="$wa/app.defconfig" defconfig >/dev/null
	grep -q "^$sym=y" "$O/.config" ||
		{ echo "error: $sym is not enabled in $O/.config - unmet Config.in dependency?" >&2; return 1; }

	# The package and its dependencies only: nothing else in the tree goes
	# into the bundle, and a whole image is hours more.
	echo "    building $APP_PACKAGE and its dependencies"
	make -C "$BUILDROOT_DIR" O="$O" BR2_EXTERNAL="$EXT" "$APP_PACKAGE"

	br_package_set "$OB" > "$wa/baseline.pkgs"
	br_package_set "$O"  > "$wa/app.pkgs"
	LC_ALL=C comm -13 "$wa/baseline.pkgs" "$wa/app.pkgs" > "$wa/bundle.pkgs"
	echo "    $(wc -l < "$wa/bundle.pkgs" | tr -d ' ') packages beyond the baseline"

	list="$O/build/packages-file-list.txt"
	[ -f "$list" ] || { echo "error: no $list (did the build finish?)" >&2; return 1; }
	# Lines are "<package>,<./path>"; keep the paths belonging to our packages.
	LC_ALL=C awk -F, 'NR==FNR { want[$0]; next } ($1 in want) { sub(/^[^,]*,/, ""); print }' \
		"$wa/bundle.pkgs" "$list" | LC_ALL=C sort -u > "$wa/files"
	[ -s "$wa/files" ] || { echo "error: no files attributed to $APP_PACKAGE" >&2; return 1; }
	echo "    $(wc -l < "$wa/files" | tr -d ' ') files staged"

	# Copy at their original prefix-relative paths: schemas, typelibs and
	# pixbuf loaders all have a prefix compiled in, and run.sh points the
	# matching environment variables at this tree.
	pfx="$BUNDLE/prefix/$arch"
	mkdir -p "$pfx"
	tar -C "$O/target" -cf - -T "$wa/files" 2>/dev/null | tar -C "$pfx" -xf -
}

# ---- clang mode ----------------------------------------------------------
# Helpers recipes call from app_fetch/app_build, so a recipe stays a handful of
# variables and the couple of lines that are actually specific to the port.

# fetch_git <dir> <repo> <ref> [submodules]
# Shallow checkout of a tag or a commit (both work: GitHub serves an arbitrary
# SHA to fetch, which --branch cannot take). Cached across runs.
fetch_git() {
	_d="$1"; _r="$2"; _ref="$3"
	if [ -d "$_d/.git" ]; then
		echo "  sources: $_d (cached)"
		return 0
	fi
	rm -rf "$_d"; mkdir -p "$_d"
	git -C "$_d" init -q
	git -C "$_d" remote add origin "$_r"
	git -C "$_d" fetch -q --depth 1 origin "$_ref"
	git -C "$_d" checkout -q FETCH_HEAD
	if [ "${4:-}" = submodules ]; then
		git -C "$_d" submodule update -q --init --depth 1 --recursive
	fi
	return 0
}

# cmake_cross <triple> <sysroot> <srcdir> <builddir> [extra -D...]
# Configure and build a CMake project against an SDK sysroot: clang driven with
# --target, lld linking, and every search confined to the sysroot so a host
# header or .pc file can never answer for the target.
cmake_cross() {
	_t="$1"; _s="$2"; _src="$3"; _b="$4"; shift 4
	PKG_CONFIG_SYSROOT_DIR="$_s" \
	PKG_CONFIG_LIBDIR="$_s/usr/lib/pkgconfig:$_s/usr/share/pkgconfig" \
	cmake -S "$_src" -B "$_b" \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_SYSTEM_NAME=Linux \
		-DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
		-DCMAKE_SYSTEM_PROCESSOR="${_t%%-*}" \
		-DCMAKE_SYSROOT="$_s" \
		-DCMAKE_C_COMPILER="$CLANG" \
		-DCMAKE_CXX_COMPILER="$CLANGXX" \
		-DCMAKE_C_COMPILER_TARGET="$_t" \
		-DCMAKE_CXX_COMPILER_TARGET="$_t" \
		-DCMAKE_EXE_LINKER_FLAGS="-fuse-ld=lld" \
		-DCMAKE_FIND_ROOT_PATH="$_s" \
		-DCMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER \
		-DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY \
		-DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
		-DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY \
		"$@" >/dev/null
	cmake --build "$_b" --parallel
}

# take_binary <builddir> <name> <out> - the built executable, wherever the
# project left it (few of these games install anything).
take_binary() {
	_bin="$1/$2"
	[ -f "$_bin" ] || _bin="$(find "$1" -maxdepth 3 -type f -name "$2" | head -1)"
	[ -n "$_bin" ] && [ -f "$_bin" ] || { echo "error: no $2 under $1" >&2; return 1; }
	cp "$_bin" "$3"
}

WORK="$OUT/.build/$APP_ID"
BUNDLE="$OUT/$APP_ID.app"
mkdir -p "$WORK"
rm -rf "$BUNDLE"
mkdir -p "$BUNDLE/bin" "$BUNDLE/resources"

echo "==> $APP_NAME $APP_VERSION ($APP_ID)"
if command -v app_fetch >/dev/null; then
	SRC_DIR="$WORK/src"
	app_fetch "$SRC_DIR"
fi

BUILT=""
for arch in $ARCHES; do
	triple="$(triple_for_arch "$arch")" || { echo "  skip $arch: unknown architecture" >&2; continue; }
	if [ "$APP_MODE" = buildroot ]; then
		echo "--> $arch (buildroot)"
		build_arch_buildroot "$arch" || exit 1
		# The format wants the executable at bin/<arch>/ and libraries at
		# lib/<arch>/. Both are symlinks into the prefix tree rather than second
		# copies: the payload can be hundreds of MB, and a symlink costs nothing
		# in a squashfs.
		pfx="$BUNDLE/prefix/$arch"
		exe="$(cd "$pfx" && find . -type f -perm -u+x -name "$APP_EXECUTABLE" | head -1)"
		[ -n "$exe" ] || { echo "error: no $APP_EXECUTABLE in the staged files" >&2; exit 1; }
		install -d "$BUNDLE/bin/$arch"
		ln -sfn "../../prefix/$arch/${exe#./}" "$BUNDLE/bin/$arch/$APP_EXECUTABLE"
		install -d "$BUNDLE/lib"
		[ -d "$pfx/usr/lib" ] && ln -sfn "../prefix/$arch/usr/lib" "$BUNDLE/lib/$arch"
	else
		sysroot="$(sysroot_for_triple "$triple")" || { echo "  skip $arch: $SDK has no $triple" >&2; continue; }
		echo "--> $arch ($triple)"
		binary="$WORK/$arch/$APP_EXECUTABLE"
		mkdir -p "$WORK/$arch"
		app_build "$arch" "$triple" "$sysroot" "$binary"
		[ -f "$binary" ] || { echo "error: $arch build produced no $binary" >&2; exit 1; }
		install -d "$BUNDLE/bin/$arch"
		install -m 755 "$binary" "$BUNDLE/bin/$arch/$APP_EXECUTABLE"
		strip_elf "$BUNDLE/bin/$arch/$APP_EXECUTABLE"
	fi
	BUILT="$BUILT $arch"
done
[ -n "$BUILT" ] || { echo "error: nothing built" >&2; exit 1; }

# Architecture-independent payload, plus whatever paths the binary opens
# relative to its working directory (the launcher cds to the bundle root).
if command -v app_stage >/dev/null; then
	echo "==> Staging resources"
	app_stage "$BUNDLE"
fi

# manifest.json. "architectures" is ordered best-first: the launcher takes the
# first entry it can run, so a native slot must precede one needing a
# translator.
echo "==> Writing manifest.json"
arch_json=""
for arch in $ARCH_ORDER; do
	case " $BUILT " in *" $arch "*) arch_json="$arch_json${arch_json:+, }\"$arch\"" ;; esac
done
caps_json=""
for cap in $APP_CAPABILITIES; do caps_json="$caps_json${caps_json:+, }\"$cap\""; done
{
	printf '{\n'
	printf '  "formatVersion" : 1,\n'
	printf '  "id" : "%s",\n' "$APP_ID"
	printf '  "name" : "%s",\n' "$APP_NAME"
	printf '  "description" : "%s",\n' "$APP_DESCRIPTION"
	printf '  "sdk" : "%s",\n' "${APP_SDK:-1.0}"
	printf '  "executable" : "%s",\n' "$APP_EXECUTABLE"
	printf '  "version" : "%s",\n' "$APP_VERSION"
	printf '  "build" : "%s",\n' "$APP_BUILD"
	[ -n "${APP_COPYRIGHT:-}" ] && printf '  "copyright" : "%s",\n' "$APP_COPYRIGHT"
	[ -n "$caps_json" ] && printf '  "capabilities" : [ %s ],\n' "$caps_json"
	printf '  "architectures" : [ %s ]\n' "$arch_json"
	printf '}\n'
} > "$BUNDLE/manifest.json"

# run.sh: the bundle's own launcher, so a bundle runs from a plain shell as
# well as through the frontend. es-launch finds run.sh at the flat root, cds
# to the mount and runs it - but it exports no LD_LIBRARY_PATH, so private
# libraries are this script's business.
echo "==> Writing run.sh"
cat > "$BUNDLE/run.sh" <<EOF
#!/bin/sh
# Generated by util/make-app-bundle.sh - regenerate rather than edit.
#
# No "set -e": every slot below is tried in turn and a missing one returns 1,
# which under -e would exit here instead of falling through to the next
# architecture - taking the required diagnostic with it.
set -u
HERE=\$(CDPATH= cd -- "\$(dirname -- "\$0")" && pwd) || exit 1
cd "\$HERE" || exit 1
${APP_RUN_ENV}
run() {
	arch=\$1; shift
	bin="\$HERE/bin/\$arch/$APP_EXECUTABLE"
	[ -x "\$bin" ] || return 1
	[ -d "\$HERE/lib/\$arch" ] && export LD_LIBRARY_PATH="\$HERE/lib/\$arch\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
	# A bundle carrying libraries the image does not ship keeps them at their
	# original prefix, because schemas, typelibs and loader caches have that
	# prefix compiled in. Point each consumer at the tree, but only when the
	# bundle actually has one - a bundle that only needs the image's own
	# libraries has no prefix/ at all and none of this applies.
	P="\$HERE/prefix/\$arch"
	if [ -d "\$P" ]; then
		[ -d "\$P/usr/share" ] &&
			export XDG_DATA_DIRS="\$P/usr/share\${XDG_DATA_DIRS:+:\$XDG_DATA_DIRS}:/usr/share"
		[ -d "\$P/usr/share/glib-2.0/schemas" ] &&
			export GSETTINGS_SCHEMA_DIR="\$P/usr/share/glib-2.0/schemas"
		[ -d "\$P/usr/lib/girepository-1.0" ] &&
			export GI_TYPELIB_PATH="\$P/usr/lib/girepository-1.0\${GI_TYPELIB_PATH:+:\$GI_TYPELIB_PATH}"
		[ -d "\$P/usr/lib/gio/modules" ] &&
			export GIO_MODULE_DIR="\$P/usr/lib/gio/modules"
		for c in "\$P"/usr/lib/gdk-pixbuf-2.0/*/loaders.cache; do
			[ -f "\$c" ] && export GDK_PIXBUF_MODULE_FILE="\$c"
		done
		[ -d "\$P/usr/lib/locale" ] && export LOCPATH="\$P/usr/lib/locale"
	fi
	exec "\$@" "\$bin"
}

# Native first, then a translator. box64/box86 run x86 builds on ARM.
case "\$(uname -m)" in
	aarch64|arm64)
		run arm64
		run armv7
		command -v box64 >/dev/null 2>&1 && run x86_64 box64
		command -v box86 >/dev/null 2>&1 && run i386 box86
		;;
	armv7l|armv7|armv6l|arm)
		run armv7
		command -v box86 >/dev/null 2>&1 && run i386 box86
		;;
	x86_64|amd64)
		run x86_64
		run i386
		;;
	i386|i486|i586|i686)
		run i386
		;;
	ppc|ppc7400|ppc7450)
		run ppc
		;;
esac
echo "run.sh: no runnable binary for \$(uname -m)" >&2
exit 1
EOF
chmod 755 "$BUNDLE/run.sh"

[ "$PACK" = 1 ] && pack_bundle "$BUNDLE" "$OUT/$APP_ID.app.squashfs"

echo "bundle    : $BUNDLE"
echo "arches    :$BUILT"
echo "clang     : $CLANG"
echo "strip     : ${STRIP:-<none, binaries not stripped>}"
