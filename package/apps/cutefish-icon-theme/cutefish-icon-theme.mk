################################################################################
#
# cutefish-icon-theme
#
################################################################################

# 2026-12-07. The last release, 0.8 of 2022, is of the theme before it was
# drawn anew.
CUTEFISH_ICON_THEME_VERSION = e8cd78d458b1405aa50afa1074c360eed7d7faf5
CUTEFISH_ICON_THEME_SITE = $(call github,cutefishos,icons,$(CUTEFISH_ICON_THEME_VERSION))
CUTEFISH_ICON_THEME_LICENSE = GPL-3.0
CUTEFISH_ICON_THEME_LICENSE_FILES = LICENSE
# rsvg-convert, which draws the icons.
CUTEFISH_ICON_THEME_DEPENDENCIES = host-librsvg host-python3

CUTEFISH_ICON_THEME_SVG_DIR = $(@D)/buildroot-install
CUTEFISH_ICON_THEME_TARGET_DIR = $(TARGET_DIR)/usr/share/icons/Cutefish

# The theme installs SVGs. It is installed beside the build, and what
# reaches the target is the same tree as PNGs, made by elementary's script.
define CUTEFISH_ICON_THEME_INSTALL_TARGET_CMDS
	rm -rf $(CUTEFISH_ICON_THEME_SVG_DIR) $(CUTEFISH_ICON_THEME_TARGET_DIR)
	$(TARGET_MAKE_ENV) DESTDIR=$(CUTEFISH_ICON_THEME_SVG_DIR) \
		$(BR2_CMAKE) --install $(CUTEFISH_ICON_THEME_BUILDDIR)
	$(HOST_DIR)/bin/python3 \
		$(BR2_EXTERNAL_SWIFTLINUXPORTS_PATH)/package/apps/elementary-icon-theme/render-icons.py \
		--rsvg-convert $(HOST_DIR)/bin/rsvg-convert \
		--jobs $(PARALLEL_JOBS) \
		$(CUTEFISH_ICON_THEME_SVG_DIR)/usr/share/icons/Cutefish \
		$(CUTEFISH_ICON_THEME_TARGET_DIR)
endef

$(eval $(cmake-package))
