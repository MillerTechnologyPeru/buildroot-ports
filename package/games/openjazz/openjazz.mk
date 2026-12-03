################################################################################
#
# OPENJAZZ
#
################################################################################
# Version.: Commits on Sep 1, 2026
OPENJAZZ_VERSION = a1626f4edd4a7af72c54103021790c56d8ecfced
OPENJAZZ_SITE = $(call github,AlisterT,openjazz,$(OPENJAZZ_VERSION))
OPENJAZZ_DEPENDENCIES = sdl2
OPENJAZZ_LICENSE = GPL-2.0
OPENJAZZ_LICENSE_FILES = COPYING

# SDL2 is upstream's default backend; the bundled xmp is used for music
# so a libxmp in staging does not change the build.
OPENJAZZ_CONF_OPTS = \
	-DSDL_VERSION=2 \
	-DLEGACY_SDL=OFF \
	-DNETWORK=ON \
	-DPORTABLE=OFF \
	-DENABLE_JJ2=OFF \
	-DCMAKE_DISABLE_FIND_PACKAGE_libxmp=ON \
	-DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON \
	-DDATAPATH=/userdata/roms/openjazz \
	-DCONFIGPATH=/userdata/system/configs \
	-DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -DFULLSCREEN_ONLY"

define OPENJAZZ_POST_PROCESS
	mkdir -p $(TARGET_DIR)/usr/share/evmapy
	cp $(BR2_EXTERNAL_SWIFTLINUXPORTS_PATH)/package/games/openjazz/openjazz.keys $(TARGET_DIR)/usr/share/evmapy
	cp $(BR2_EXTERNAL_SWIFTLINUXPORTS_PATH)/package/games/openjazz/openjazz.cfg $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/openjazz.cfg
endef

$(eval $(cmake-package))
