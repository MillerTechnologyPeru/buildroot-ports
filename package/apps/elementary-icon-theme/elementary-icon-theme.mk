################################################################################
#
# elementary-icon-theme
#
################################################################################

ELEMENTARY_ICON_THEME_VERSION = 8.2.0
ELEMENTARY_ICON_THEME_SITE = $(call github,elementary,icons,$(ELEMENTARY_ICON_THEME_VERSION))
ELEMENTARY_ICON_THEME_LICENSE = GPL-3.0+
ELEMENTARY_ICON_THEME_LICENSE_FILES = COPYING
# rsvg-convert, which draws the icons. python3 composites the file type
# icons as the theme is built, and renders them afterwards.
ELEMENTARY_ICON_THEME_DEPENDENCIES = host-librsvg host-python3

# One set of drawings for screens with a pixel to the point and one for
# those with two; the theme's own default adds a third. No volume icon in
# the root directory, and no palettes for GIMP and Inkscape.
ELEMENTARY_ICON_THEME_CONF_OPTS = \
	-Dscale_factors=1,2 \
	-Dvolume_icons=false \
	-Dpalettes=false

ELEMENTARY_ICON_THEME_SVG_DIR = $(@D)/buildroot-install
ELEMENTARY_ICON_THEME_TARGET_DIR = $(TARGET_DIR)/usr/share/icons/elementary

# The theme installs SVGs, with an index that calls every directory
# scalable. It is installed beside the build, and what reaches the target
# is the same tree as PNGs, with an index that gives each directory its one
# size (render-icons.py).
define ELEMENTARY_ICON_THEME_INSTALL_TARGET_CMDS
	rm -rf $(ELEMENTARY_ICON_THEME_SVG_DIR) $(ELEMENTARY_ICON_THEME_TARGET_DIR)
	$(TARGET_MAKE_ENV) $(ELEMENTARY_ICON_THEME_NINJA_ENV) \
		DESTDIR=$(ELEMENTARY_ICON_THEME_SVG_DIR) \
		$(NINJA) $(NINJA_OPTS) -C $(ELEMENTARY_ICON_THEME_SRCDIR)/buildroot-build install
	$(HOST_DIR)/bin/python3 $(ELEMENTARY_ICON_THEME_PKGDIR)/render-icons.py \
		--rsvg-convert $(HOST_DIR)/bin/rsvg-convert \
		--jobs $(PARALLEL_JOBS) \
		$(ELEMENTARY_ICON_THEME_SVG_DIR)/usr/share/icons/elementary \
		$(ELEMENTARY_ICON_THEME_TARGET_DIR)
endef

$(eval $(meson-package))
