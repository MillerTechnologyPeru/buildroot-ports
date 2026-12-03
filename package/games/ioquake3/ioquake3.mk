################################################################################
#
# ioquake3
#
################################################################################
# Version: Commits on Nov 4, 2026
IOQUAKE3_VERSION = 52088b9eae247d8e321c8dc1fb49a879652854f9
IOQUAKE3_SITE = $(call github,ioquake,ioq3,$(IOQUAKE3_VERSION))
IOQUAKE3_LICENSE = GPL-2.0
IOQUAKE3_LICENSE_FILE = COPYING.txt

IOQUAKE3_DEPENDENCIES = sdl2

IOQUAKE3_SUPPORTS_IN_SOURCE_BUILD = NO

IOQUAKE3_CONF_OPTS += -DBUILD_SERVER=OFF
IOQUAKE3_CONF_OPTS += -DBUILD_CLIENT=ON
IOQUAKE3_CONF_OPTS += -DBUILD_RENDERER_GL1=ON
IOQUAKE3_CONF_OPTS += -DBUILD_RENDERER_GL2=ON
IOQUAKE3_CONF_OPTS += -DBUILD_GAME_LIBRARIES=OFF
IOQUAKE3_CONF_OPTS += -DBUILD_GAME_QVMS=OFF
IOQUAKE3_CONF_OPTS += -DUSE_RENDERER_DLOPEN=ON

ifeq ($(BR2_PACKAGE_GL4ES),y)
    IOQUAKE3_DEPENDENCIES += gl4es
endif

# The client and the renderer libraries it dlopens all live together
# in /usr/bin/ioquake3
define IOQUAKE3_INSTALL_TARGET_CMDS
	$(TARGET_MAKE_ENV) $(BR2_CMAKE) --install $(IOQUAKE3_BUILDDIR) \
		--prefix $(TARGET_DIR)/usr/bin/ioquake3
endef

define IOQUAKE3_EVMAPY
	mkdir -p $(TARGET_DIR)/usr/share/evmapy
	cp $(BR2_EXTERNAL_SWIFTLINUXPORTS_PATH)/package/games/ioquake3/quake3.keys \
	    $(TARGET_DIR)/usr/share/evmapy
endef

IOQUAKE3_POST_INSTALL_TARGET_HOOKS += IOQUAKE3_EVMAPY

$(eval $(cmake-package))
