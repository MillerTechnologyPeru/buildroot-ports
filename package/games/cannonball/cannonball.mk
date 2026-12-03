################################################################################
#
# cannonball
#
################################################################################
# Version.: Commits on Jan 30, 2022
CANNONBALL_VERSION = 27493ebf62be3498dff93ed6a45e8e2db819bae1
CANNONBALL_SITE = $(call github,djyt,cannonball,$(CANNONBALL_VERSION))
CANNONBALL_LICENSE = GPLv2
CANNONBALL_DEPENDENCIES = sdl2 boost

# The CMake project lives in cmake/ and refers to ../src and ../res.
CANNONBALL_SUBDIR = cmake

# We need to build out-of-tree
CANNONBALL_SUPPORTS_IN_SOURCE_BUILD = NO

# cmake_minimum_required(VERSION 3.3.2) is below what CMake 4 accepts.
CANNONBALL_CONF_OPTS += -DCMAKE_POLICY_VERSION_MINIMUM=3.5

# -DTARGET names a platform file in cmake/; an unknown one falls back to
# win64-opengl.cmake. OpenGLES where it exists (linux-opengles.cmake comes
# from our patches), desktop OpenGL otherwise (upstream's linux.cmake links
# libGL but leaves the renderer choice to OPENGL).
ifeq ($(BR2_PACKAGE_HAS_LIBGLES),y)
CANNONBALL_DEPENDENCIES += libgles
CANNONBALL_CONF_OPTS += -DTARGET=linux-opengles.cmake
else
CANNONBALL_DEPENDENCIES += libgl
CANNONBALL_CONF_OPTS += -DTARGET=linux.cmake -DOPENGL=1
endif

# Built-in default paths (config.xml can still override rompath, respath and
# savepath, and -cfgfile the config.xml location)
CANNONBALL_CONF_OPTS += -Droms_directory=/userdata/roms/cannonball/ -Dxml_directory=/userdata/system/configs/cannonball/ -Dres_directory=/userdata/system/configs/cannonball/

# Upstream's platform files no longer add -O3, and setting CMAKE_CXX_FLAGS
# replaces Buildroot's own CXXFLAGS, so pass both along with LTO.
# Enabling LTO as hires mode tends to be slow, it does help video rendering loops
CANNONBALL_CONF_OPTS += \
	-DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -O3 -flto" \
	-DCMAKE_EXE_LINKER_FLAGS="$(TARGET_LDFLAGS) -flto"

define CANNONBALL_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/cmake/buildroot-build/cannonball $(TARGET_DIR)/usr/bin/cannonball
	$(INSTALL) -D -m 0644 $(@D)/res/tilemap.bin $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/cannonball/tilemap.bin
	$(INSTALL) -D -m 0644 $(@D)/res/tilepatch.bin $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/cannonball/tilepatch.bin
	$(INSTALL) -D -m 0644 $(@D)/res/gamecontrollerdb.txt $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/cannonball/gamecontrollerdb.txt
	$(INSTALL) -D -m 0644 $(@D)/res/config.xml $(TARGET_DIR)/usr/share/batocera/datainit/system/configs/cannonball/config_help.txt
endef

$(eval $(cmake-package))
