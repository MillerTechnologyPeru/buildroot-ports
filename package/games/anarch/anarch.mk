################################################################################
#
# anarch
#
# The only tag, 1.0, is from 2020; this is master, with the fixes since.
# Upstream builds with make.sh, which runs g++ on main_sdl.c and nothing
# else: the game is that one translation unit with its headers, assets
# included. It is C, so it is compiled as C here, as gnu99 rather than
# c99 so that glibc declares usleep.
#
################################################################################

ANARCH_VERSION = 6f90562161200682459e772f1dacb747f23c5f95
ANARCH_SITE = https://gitlab.com/drummyfish/anarch/-/archive/$(ANARCH_VERSION)
ANARCH_LICENSE = CC0-1.0
ANARCH_LICENSE_FILES = LICENSE
ANARCH_DEPENDENCIES = host-pkgconf sdl2

define ANARCH_BUILD_CMDS
	cd $(@D) && $(TARGET_CC) $(TARGET_CFLAGS) -std=gnu99 \
		-Wno-unused-parameter -Wno-missing-field-initializers \
		$$($(PKG_CONFIG_HOST_BINARY) --cflags sdl2) \
		-o anarch main_sdl.c $(TARGET_LDFLAGS) \
		$$($(PKG_CONFIG_HOST_BINARY) --libs sdl2)
endef

# The game reads and writes anarch.sav in its working directory, so the
# anarch launcher runs it from the user's data directory.
define ANARCH_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/anarch $(TARGET_DIR)/usr/lib/anarch/anarch
	$(INSTALL) -D -m 0755 $(ANARCH_PKGDIR)/anarch $(TARGET_DIR)/usr/bin/anarch
	$(INSTALL) -D -m 0644 $(ANARCH_PKGDIR)/anarch.desktop \
		$(TARGET_DIR)/usr/share/applications/anarch.desktop
	$(INSTALL) -D -m 0644 $(@D)/media/logo_big.png \
		$(TARGET_DIR)/usr/share/icons/hicolor/128x128/apps/anarch.png
endef

$(eval $(generic-package))
