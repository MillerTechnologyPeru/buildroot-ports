################################################################################
#
# banana-player
#
################################################################################

BANANA_PLAYER_VERSION = 902a561cb6df9a265e1b9bb3487bd7f2230451a3
BANANA_PLAYER_SITE = $(call github,tonywei92,banana-player,$(BANANA_PLAYER_VERSION))
BANANA_PLAYER_LICENSE = MIT, OFL-1.1 (fonts)
BANANA_PLAYER_LICENSE_FILES = LICENSE
BANANA_PLAYER_DEPENDENCIES = \
	host-pkgconf mpv sdl2 sdl2_ttf ffmpeg zlib openssl libcurl jpeg libpng
# OpenGL ES 2 through SDL2, as on the RG DS. Network folders need libsmb2,
# which Buildroot does not package; the Java manga extensions are not
# installed.
BANANA_PLAYER_CONF_OPTS = -DBP_GLES=ON -DBP_NET=OFF -DBP_TOOLS=OFF

ifeq ($(BR2_PACKAGE_LIBARCHIVE),y)
BANANA_PLAYER_DEPENDENCIES += libarchive
endif

# The player only: the project also builds its tests by default.
define BANANA_PLAYER_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(BR2_CMAKE) --build $(BANANA_PLAYER_BUILDDIR) \
		--target banana-player -j$(PARALLEL_JOBS)
endef

# No install rules upstream: laid out as its own bundle has it, the
# executable in bin/ and its pictures and fonts in ../share/banana-player,
# where it looks.
define BANANA_PLAYER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(BANANA_PLAYER_BUILDDIR)/banana-player \
		$(TARGET_DIR)/usr/bin/banana-player
	rm -rf $(TARGET_DIR)/usr/share/banana-player
	mkdir -p $(TARGET_DIR)/usr/share/banana-player
	cp -R $(@D)/assets/fonts $(@D)/assets/icons $(TARGET_DIR)/usr/share/banana-player/
	$(INSTALL) -m 0644 $(@D)/packaging/support/kofi-qr.png \
		$(TARGET_DIR)/usr/share/banana-player/
	$(INSTALL) -D -m 0755 $(BANANA_PLAYER_PKGDIR)/banana-player.sh \
		"$(TARGET_DIR)/usr/share/roms-homebrew/ports/Banana Player.sh"
endef

$(eval $(cmake-package))
