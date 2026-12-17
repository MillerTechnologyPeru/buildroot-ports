################################################################################
#
# chestnut
#
# Chestnut's desktop app, built from source. Releases come from the
# default branch (main), whose head is the v0.0.16 tag; the engine
# (qemu-ios/) is pinned to the matching release of its own main.
#
# Two binaries of the Rust workspace are built: the app (crate lighttouch,
# which is also its own worker process, one per running device) and
# firmwarekit (crate lighttouch-firmware), which the app runs to prepare a
# device. The workspace's root Cargo.toml is a virtual manifest, so the
# install step copies the binaries out of cargo's target directory.
#
# Linked libraries: OpenSSL (openssl-sys, from pkg-config: the lockdown
# TLS and the guest web proxy) and alsa-lib (cpal). The C++ core in
# Portable/, zlib and SQLite are compiled by the crates themselves. The
# window (winit, glow) dlopens EGL, Wayland and X11 at run time, so they
# are not build dependencies; so do rfd's file dialogs, which ask
# xdg-desktop-portal through a dlopened libdbus and fall back to zenity. The
# engine and the USB bridge are loaded and started at run time too.
#
################################################################################

CHESTNUT_VERSION = e9b8d8e2e00014c8911d6c64c9c5c1d081d5a1f0
CHESTNUT_SITE = $(call github,blake-lucas,Chestnut,$(CHESTNUT_VERSION))
# firmwarekit compiles in a patched iBoot32Patcher (GPL-3.0+); the app
# carries the Inter (OFL-1.1) and Phosphor (MIT) fonts.
CHESTNUT_LICENSE = GPL-2.0+, GPL-3.0+ (iBoot32Patcher), OFL-1.1 (Inter font), MIT (Phosphor font)
CHESTNUT_LICENSE_FILES = \
	LICENSE \
	crates/lighttouch-firmware/vendor/iBoot32Patcher/LICENSE \
	crates/lighttouch/assets/fonts/Inter-LICENSE.txt \
	crates/lighttouch/assets/fonts/Phosphor-LICENSE-MIT.txt

CHESTNUT_DEPENDENCIES = host-pkgconf alsa-lib openssl

CHESTNUT_CARGO_BUILD_OPTS = \
	--package lighttouch \
	--package lighttouch-firmware \
	--bins

# The commit logs and problem reports name: the archive has no .git for
# lighttouch-core's build script to ask.
CHESTNUT_CARGO_ENV = LIGHTTOUCH_COMMIT=$(CHESTNUT_VERSION)

CHESTNUT_BIN_DIR = target/$(RUSTC_TARGET_NAME)/$(if $(BR2_ENABLE_DEBUG),debug,release)

# The app finds its resources (the engine, firmwarekit, the USB bridge) in
# ../lib/lighttouch from its executable. The desktop entry is named for
# the window's app id, which GNOME on Wayland matches to find its icon.
define CHESTNUT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/$(CHESTNUT_BIN_DIR)/lighttouch \
		$(TARGET_DIR)/usr/bin/lighttouch
	$(INSTALL) -D -m 0755 $(@D)/$(CHESTNUT_BIN_DIR)/firmwarekit \
		$(TARGET_DIR)/usr/lib/lighttouch/firmwarekit
	$(INSTALL) -D -m 0644 $(CHESTNUT_PKGDIR)/files/org.lighttouch.LightTouch.desktop \
		$(TARGET_DIR)/usr/share/applications/org.lighttouch.LightTouch.desktop
	$(INSTALL) -D -m 0644 $(@D)/crates/lighttouch/assets/icon/lighttouch.png \
		$(TARGET_DIR)/usr/share/icons/hicolor/256x256/apps/org.lighttouch.LightTouch.png
endef

$(eval $(cargo-package))
