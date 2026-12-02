################################################################################
#
# silica
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SILICA_VERSION = b4d06c44327fd4672d68f17705ee53db3157389f
SILICA_SITE = $(call github,PureSwift,Silica,$(SILICA_VERSION))
SILICA_LICENSE = MIT
SILICA_LICENSE_FILES = LICENSE
SILICA_DEPENDENCIES = swift-foundation swift-cairo swift-fontconfig

SILICA_LIBRARIES = Silica SilicaCairo

# Loading the Cairo module loads its C modules, whose headers cairo and
# FreeType install in their own directories.
SILICA_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/cairo \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2

# Without library evolution, like the Cairo and FontConfig modules it is
# built on: the image's Swift libraries are built together, by one compiler.
SILICA_CONF_OPTS = \
	-DSILICA_BUILD_CAIRO=ON \
	-DSILICA_ENABLE_LIBRARY_EVOLUTION=OFF

# libCoreGraphics: Darwin's CoreGraphics C API, drawn by Silica, which the
# project installs in /usr/lib, with its headers and module map in
# /usr/include/CoreGraphics.
ifeq ($(BR2_PACKAGE_SILICA_COREGRAPHICS),y)
SILICA_CONF_OPTS += -DSILICA_BUILD_COREGRAPHICS=ON
define SILICA_INSTALL_COREGRAPHICS
	$(INSTALL) -D -m 0755 $(STAGING_DIR)/usr/lib/libCoreGraphics.so \
		$(TARGET_DIR)/usr/lib/libCoreGraphics.so
endef
SILICA_POST_INSTALL_TARGET_HOOKS += SILICA_INSTALL_COREGRAPHICS
else
SILICA_CONF_OPTS += -DSILICA_BUILD_COREGRAPHICS=OFF
endif

$(eval $(swift-cmake-package))
