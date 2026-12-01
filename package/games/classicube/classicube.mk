################################################################################
#
# classicube
#
# Upstream's Linux build is misc/makefiles/linux.mk, for X11 with -Werror.
# Its variables are set on the command line here, which overrides every
# assignment in it: the SDL3 window backend instead of X11 (so the game is a
# Wayland client under sway and wlmaker), Buildroot's flags, and no -Werror,
# so a newer GCC's new warnings do not stop the build.
#
################################################################################

CLASSICUBE_VERSION = 1.4.0
CLASSICUBE_SITE = $(call github,ClassiCube,ClassiCube,$(CLASSICUBE_VERSION))
# The client is BSD-3-Clause; the BearSSL it builds in is MIT.
CLASSICUBE_LICENSE = BSD-3-Clause, MIT (BearSSL)
CLASSICUBE_LICENSE_FILES = license.txt
CLASSICUBE_DEPENDENCIES = sdl3 libgl

# The flags linux.mk and common_config.mk would set, minus -Werror and the
# X11 backend's libraries. OpenAL is opened at run time, not linked.
CLASSICUBE_MAKE_OPTS = \
	CC="$(TARGET_CC)" \
	CFLAGS="$(TARGET_CFLAGS) -fvisibility=hidden -fno-ident -fno-math-errno \
		-DCC_WIN_BACKEND=CC_WIN_BACKEND_SDL3" \
	LDFLAGS="$(TARGET_LDFLAGS) -rdynamic" \
	LIBS="-lSDL3 -lGL -lpthread -ldl -lm" \
	TRACK_DEPENDENCIES=0

define CLASSICUBE_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) -f misc/makefiles/linux.mk \
		$(CLASSICUBE_MAKE_OPTS)
endef

# The game keeps its options, worlds and downloaded packs in the working
# directory, so the classicube launcher runs it from the user's data
# directory, as upstream's Flatpak does.
define CLASSICUBE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/ClassiCube \
		$(TARGET_DIR)/usr/lib/classicube/ClassiCube
	$(INSTALL) -D -m 0755 $(CLASSICUBE_PKGDIR)/classicube \
		$(TARGET_DIR)/usr/bin/classicube
	$(INSTALL) -D -m 0644 $(CLASSICUBE_PKGDIR)/classicube.desktop \
		$(TARGET_DIR)/usr/share/applications/classicube.desktop
	$(INSTALL) -D -m 0644 $(@D)/misc/flatpak/net.classicube.flatpak.client.svg \
		$(TARGET_DIR)/usr/share/icons/hicolor/scalable/apps/classicube.svg
endef

$(eval $(generic-package))
