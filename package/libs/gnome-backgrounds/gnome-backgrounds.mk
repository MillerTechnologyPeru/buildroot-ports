################################################################################
#
# gnome-backgrounds
#
# The wallpapers gsettings-desktop-schemas already points at. Its compiled
# schema names them by absolute path,
#
#   file:///usr/share/backgrounds/gnome/adwaita-timed.xml
#   file:///usr/share/backgrounds/gnome/adwaita-d.jpg
#   file:///usr/share/backgrounds/gnome/adwaita-l.jpg
#
# and without the files the shell has nothing to draw and falls back to a flat
# colour. Nothing fails and nothing is logged; the desktop just comes up plain.
#
# Data only - no compilation - but it is 38 MB of it, which is most of what
# this package costs.
#
################################################################################

GNOME_BACKGROUNDS_VERSION = 48.0
GNOME_BACKGROUNDS_SOURCE = gnome-backgrounds-$(GNOME_BACKGROUNDS_VERSION).tar.xz
GNOME_BACKGROUNDS_SITE = https://download.gnome.org/sources/gnome-backgrounds/48
GNOME_BACKGROUNDS_LICENSE = CC-BY-SA-3.0, CC-BY-2.0, GPL-2.0+
GNOME_BACKGROUNDS_LICENSE_FILES = COPYING
GNOME_BACKGROUNDS_DEPENDENCIES = host-pkgconf

# Those that aren't named are taken out again. A name that isn't one of them
# stops the build.
GNOME_BACKGROUNDS_NAMES = $(call qstrip,$(BR2_PACKAGE_GNOME_BACKGROUNDS_NAMES))
ifneq ($(GNOME_BACKGROUNDS_NAMES),)
define GNOME_BACKGROUNDS_KEEP_NAMED
	$(foreach name,$(GNOME_BACKGROUNDS_NAMES),
		test -e $(TARGET_DIR)/usr/share/gnome-background-properties/$(name).xml
	)
	find $(TARGET_DIR)/usr/share/backgrounds/gnome -type f \
		$(foreach name,$(GNOME_BACKGROUNDS_NAMES),! -name '$(name)-[dl].*') -delete
	find $(TARGET_DIR)/usr/share/gnome-background-properties -type f \
		$(foreach name,$(GNOME_BACKGROUNDS_NAMES),! -name '$(name).xml') -delete
endef
GNOME_BACKGROUNDS_POST_INSTALL_TARGET_HOOKS += GNOME_BACKGROUNDS_KEEP_NAMED
endif

# Most of the pictures are JPEG XL and SVG, which GNOME reads and others don't.
ifeq ($(BR2_PACKAGE_GNOME_BACKGROUNDS_JPEG),y)
GNOME_BACKGROUNDS_DEPENDENCIES += host-jxl-tools host-librsvg

define GNOME_BACKGROUNDS_RENDER
	$(GNOME_BACKGROUNDS_PKGDIR)/render-backgrounds.sh $(HOST_DIR)/bin \
		$(TARGET_DIR)/usr/share/backgrounds/gnome \
		$(TARGET_DIR)/usr/share/gnome-background-properties
endef
GNOME_BACKGROUNDS_POST_INSTALL_TARGET_HOOKS += GNOME_BACKGROUNDS_RENDER
endif

$(eval $(meson-package))
