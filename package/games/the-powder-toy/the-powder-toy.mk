################################################################################
#
# the-powder-toy
#
################################################################################

THE_POWDER_TOY_VERSION = 100.1.400
THE_POWDER_TOY_SITE = $(call github,The-Powder-Toy,The-Powder-Toy,v$(THE_POWDER_TOY_VERSION))
THE_POWDER_TOY_LICENSE = GPL-3.0
THE_POWDER_TOY_LICENSE_FILES = LICENSE
THE_POWDER_TOY_DEPENDENCIES = \
	host-pkgconf sdl2 libpng bzip2 jsoncpp fftw-single

# lua: see Config.in. ignore_updates and can_install: the image, not the
# game, decides what is installed and when it is updated.
# workaround_elusive_bzip2=simple finds libbz2 by name, since Buildroot's
# bzip2 installs no bzip2.pc.
THE_POWDER_TOY_CONF_OPTS = \
	-Dlua=none \
	-Dignore_updates=true \
	-Dcan_install=no \
	-Dworkaround_elusive_bzip2=simple

ifeq ($(BR2_PACKAGE_LIBCURL),y)
THE_POWDER_TOY_DEPENDENCIES += libcurl
THE_POWDER_TOY_CONF_OPTS += -Dhttp=true
else
THE_POWDER_TOY_CONF_OPTS += -Dhttp=false
endif

# 64-bit atomics come from libatomic on 32-bit targets such as PowerPC,
# and the link stops at "libatomic.so.1: error adding symbols: DSO missing
# from command line" without it.
ifeq ($(BR2_TOOLCHAIN_HAS_LIBATOMIC),y)
THE_POWDER_TOY_LDFLAGS = $(TARGET_LDFLAGS) -latomic
endif

# meson installs the executable only; the desktop entry and icon are ours.
define THE_POWDER_TOY_INSTALL_DESKTOP
	$(INSTALL) -D -m 0644 $(THE_POWDER_TOY_PKGDIR)/powder.desktop \
		$(TARGET_DIR)/usr/share/applications/powder.desktop
	$(INSTALL) -D -m 0644 $(@D)/resources/generated_icons/icon_exe.png \
		$(TARGET_DIR)/usr/share/icons/hicolor/256x256/apps/powder.png
endef
THE_POWDER_TOY_POST_INSTALL_TARGET_HOOKS += THE_POWDER_TOY_INSTALL_DESKTOP

$(eval $(meson-package))
