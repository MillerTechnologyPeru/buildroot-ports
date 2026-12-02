################################################################################
#
# silica
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SILICA_VERSION = 56b52807d8571a4c3652f34afc18cf54dbaae417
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

# The headers' module map, which the project installs beside them, is moved
# out of the include path: there every Swift build would find a module named
# CoreGraphics, and `#if canImport(CoreGraphics)`, which Swift code (Cacao's,
# Perry's) takes to mean Apple's, would be true. Swift code that wants the C
# API names the map with -Xcc -fmodule-map-file.
define SILICA_MOVE_COREGRAPHICS_MODULE_MAP
	mkdir -p $(STAGING_DIR)/usr/share/silica
	sed 's|umbrella header "CoreGraphics.h"|umbrella header "../../include/CoreGraphics/CoreGraphics.h"|' \
		$(STAGING_DIR)/usr/include/CoreGraphics/module.modulemap \
		> $(STAGING_DIR)/usr/share/silica/CoreGraphics.modulemap
	rm -f $(STAGING_DIR)/usr/include/CoreGraphics/module.modulemap
endef
SILICA_POST_INSTALL_STAGING_HOOKS += SILICA_MOVE_COREGRAPHICS_MODULE_MAP

define SILICA_INSTALL_COREGRAPHICS
	$(INSTALL) -D -m 0755 $(STAGING_DIR)/usr/lib/libCoreGraphics.so \
		$(TARGET_DIR)/usr/lib/libCoreGraphics.so
endef
SILICA_POST_INSTALL_TARGET_HOOKS += SILICA_INSTALL_COREGRAPHICS

# coregraphics-demo, a C program drawing with libCoreGraphics.
ifeq ($(BR2_PACKAGE_SILICA_COREGRAPHICS_DEMO),y)
SILICA_CONF_OPTS += -DSILICA_BUILD_COREGRAPHICS_DEMO=ON
SILICA_EXECUTABLES = coregraphics-demo
endif
else
SILICA_CONF_OPTS += -DSILICA_BUILD_COREGRAPHICS=OFF
endif

$(eval $(swift-cmake-package))
