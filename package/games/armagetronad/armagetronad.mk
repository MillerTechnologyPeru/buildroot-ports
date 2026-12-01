################################################################################
#
# armagetronad
#
################################################################################

ARMAGETRONAD_VERSION = 0.2.9.3.1
ARMAGETRONAD_SOURCE = armagetronad-$(ARMAGETRONAD_VERSION).tbz
# The release tarball, with configure generated; the git tags have none.
ARMAGETRONAD_SITE = https://launchpad.net/armagetronad/0.2.9/$(ARMAGETRONAD_VERSION)/+download
ARMAGETRONAD_LICENSE = GPL-2.0+
ARMAGETRONAD_LICENSE_FILES = COPYING
ARMAGETRONAD_DEPENDENCIES = \
	host-pkgconf sdl sdl_image libgl libglu libxml2 libpng libcurl

# The installation options that suit a live system - creating a user,
# links in /etc, init scripts, desktop integration, an uninstaller, moving
# a previous installation's state - would act on the build machine, so
# they are all off. --disable-games installs to /usr/bin, /usr/share and
# /etc rather than to their games subdirectories. Music needs SDL_mixer
# 1.2, and the zthread test runs a program, which cannot happen here.
ARMAGETRONAD_CONF_OPTS = \
	--disable-games \
	--disable-sysinstall \
	--disable-useradd \
	--disable-etc \
	--disable-desktop \
	--disable-initscripts \
	--disable-uninstall \
	--disable-restoreold \
	--disable-zthreadtest \
	--disable-binreloc \
	--disable-music \
	--enable-curl \
	SDL_CONFIG=$(STAGING_DIR)/usr/bin/sdl-config

define ARMAGETRONAD_INSTALL_DESKTOP
	$(INSTALL) -D -m 0644 $(ARMAGETRONAD_PKGDIR)/armagetronad.desktop \
		$(TARGET_DIR)/usr/share/applications/armagetronad.desktop
	$(INSTALL) -D -m 0644 $(@D)/desktop/icons/128x128/armagetronad.png \
		$(TARGET_DIR)/usr/share/icons/hicolor/128x128/apps/armagetronad.png
endef
ARMAGETRONAD_POST_INSTALL_TARGET_HOOKS += ARMAGETRONAD_INSTALL_DESKTOP

$(eval $(autotools-package))

# SDL 1.2 builds its OpenGL support only if it finds GLX when it is
# configured, and Buildroot's sdl package does not order itself after the
# GL provider: built first, it has no OpenGL and the game cannot open its
# window. Order it here. Prerequisites added to an existing target merge.
ifeq ($(BR2_PACKAGE_ARMAGETRONAD),y)
$(SDL_DIR)/.stamp_configured: | libgl
endif
