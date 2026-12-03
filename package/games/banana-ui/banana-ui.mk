################################################################################
#
# banana-ui
#
################################################################################

# BananaOS's menu (ui/), its themes and the defaults it reads, from the
# BananaLinux tree. Only the menu and its box-art scraper are built: the
# rest of BananaOS (its daemon, emulators, Wi-Fi and update scripts) is the
# image's own here, and the settings pages that call those scripts do
# nothing.
BANANA_UI_VERSION = 54123092f4cb8195d01b82ad12c880d35de059d0
BANANA_UI_SITE = $(call github,JorreFog,BananaLinux,$(BANANA_UI_VERSION))
BANANA_UI_LICENSE = MIT
BANANA_UI_LICENSE_FILES = LICENSE
BANANA_UI_DEPENDENCIES = host-pkgconf libdrm freetype zlib alsa-lib

define BANANA_UI_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/ui \
		CC="$(TARGET_CC)" CXX="$(TARGET_CXX)" \
		CFLAGS="$(TARGET_CFLAGS)" CXXFLAGS="$(TARGET_CXXFLAGS)" \
		LDFLAGS="$(TARGET_LDFLAGS)" PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY)" \
		banana-ui banana-scrape
endef

# The menu's assets as its Makefile installs them, the built-in themes and
# the defaults from BananaOS's rootfs, and this image's systems list and
# session.
define BANANA_UI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/ui/banana-ui $(TARGET_DIR)/usr/bin/banana-ui
	$(INSTALL) -D -m 0755 $(@D)/ui/banana-scrape $(TARGET_DIR)/usr/bin/banana-scrape
	for d in rnds splash banana lang; do \
		rm -rf $(TARGET_DIR)/usr/share/banana/$$d; \
		mkdir -p $(TARGET_DIR)/usr/share/banana/$$d; \
		cp -R $(@D)/ui/assets/$$d/. $(TARGET_DIR)/usr/share/banana/$$d/ || exit 1; \
	done
	rm -rf $(TARGET_DIR)/usr/share/banana/themes
	cp -R $(@D)/system/rootfs/usr/share/banana/themes $(TARGET_DIR)/usr/share/banana/themes
	mkdir -p $(TARGET_DIR)/usr/share/banana/apps/files
	touch $(TARGET_DIR)/usr/share/banana/apps/files/Files.app
	$(INSTALL) -D -m 0644 $(@D)/system/rootfs/etc/banana/settings.conf \
		$(TARGET_DIR)/etc/banana/settings.conf
	$(INSTALL) -D -m 0644 $(@D)/system/rootfs/etc/banana/credits.txt \
		$(TARGET_DIR)/etc/banana/credits.txt
	$(INSTALL) -D -m 0644 $(BANANA_UI_PKGDIR)/files/systems.conf \
		$(TARGET_DIR)/etc/banana/systems.conf
	$(INSTALL) -D -m 0755 $(BANANA_UI_PKGDIR)/files/banana-ui-session \
		$(TARGET_DIR)/usr/bin/banana-ui-session
endef

$(eval $(generic-package))
