################################################################################
#
# fliwheel
#
# iPod click-wheel game emulator, built from source. Upstream tags no
# releases from its default branch, so the pin is a commit on main.
#
# Only the desktop frontend's eapp binary is built: the workspace also holds
# a Tauri app (WebKitGTK, GTK 3, libappindicator), which is not wanted here.
# The root Cargo.toml is a virtual manifest, so the install step copies the
# binary out of cargo's target directory instead of "cargo install".
#
# Linked libraries: alsa-lib (cpal, through rodio). minifb dlopens
# libwayland-client, libwayland-cursor, libxkbcommon and the X11 libraries,
# so none are needed at build time. ring builds its own C and assembly.
#
# No fliwheel.hash: the cargo infrastructure repacks the archive with the
# vendored crates before hashing it, so the value can only be taken from a
# first download (see ruffle.mk).
#
################################################################################

FLIWHEEL_VERSION = 8efdf3fdedf50fd8f3024ead44879dd361def990
FLIWHEEL_SITE = $(call github,xXJSONDeruloXx,fliwheel,$(FLIWHEEL_VERSION))
FLIWHEEL_LICENSE = GPL-3.0+
FLIWHEEL_LICENSE_FILES = LICENSE

FLIWHEEL_DEPENDENCIES = host-pkgconf alsa-lib

FLIWHEEL_CARGO_BUILD_OPTS = --package fliwheel-desktop --bin eapp

FLIWHEEL_BIN_DIR = target/$(RUSTC_TARGET_NAME)/$(if $(BR2_ENABLE_DEBUG),debug,release)

define FLIWHEEL_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/$(FLIWHEEL_BIN_DIR)/eapp \
		$(TARGET_DIR)/usr/bin/fliwheel
	$(INSTALL) -D -m 0644 $(FLIWHEEL_PKGDIR)/files/fliwheel.desktop \
		$(TARGET_DIR)/usr/share/applications/io.github.fliwheel.desktop
	$(INSTALL) -D -m 0644 $(@D)/app/src-tauri/icons/128x128.png \
		$(TARGET_DIR)/usr/share/icons/hicolor/128x128/apps/io.github.fliwheel.png
endef

$(eval $(cargo-package))
