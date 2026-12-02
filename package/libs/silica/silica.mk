################################################################################
#
# silica
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SILICA_VERSION = a22a867255590a1b66e5006033ff6cdcf1b0324a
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
	if [ -f $(STAGING_DIR)/usr/include/CoreGraphics/module.modulemap ]; then \
		mkdir -p $(STAGING_DIR)/usr/share/silica && \
		sed 's|umbrella header "CoreGraphics.h"|umbrella header "../../include/CoreGraphics/CoreGraphics.h"|' \
			$(STAGING_DIR)/usr/include/CoreGraphics/module.modulemap \
			> $(STAGING_DIR)/usr/share/silica/CoreGraphics.modulemap && \
		rm -f $(STAGING_DIR)/usr/include/CoreGraphics/module.modulemap; \
	fi
endef
SILICA_POST_INSTALL_STAGING_HOOKS += SILICA_MOVE_COREGRAPHICS_MODULE_MAP

# Every symbol Silica's export list names (its first column; data symbols are
# marked in a second) must be defined in libCoreGraphics.
# If the Cairo modules cannot be imported, canImport(Cairo) turns false and
# Silica's Cairo backend and libCoreGraphics' Swift half compile to nothing,
# without an error; libCoreGraphics then links (or fails to) without its
# functions. This stops the build there, naming what is missing.
define SILICA_CHECK_COREGRAPHICS
	$(TARGET_NM) -D --defined-only $(SILICA_BUILDDIR)/lib/libCoreGraphics.so \
		| awk '{ print $$3 }' | sort -u > $(SILICA_BUILDDIR)/coregraphics-defined.txt
	grep -v '^#' $(@D)/Scripts/CoreGraphics/symbols.txt | awk 'NF { print $$1 }' | sort -u \
		| comm -23 - $(SILICA_BUILDDIR)/coregraphics-defined.txt \
		> $(SILICA_BUILDDIR)/coregraphics-missing.txt
	if [ -s $(SILICA_BUILDDIR)/coregraphics-missing.txt ]; then \
		echo "libCoreGraphics is missing $$(wc -l < $(SILICA_BUILDDIR)/coregraphics-missing.txt) of its exports, such as:"; \
		head -5 $(SILICA_BUILDDIR)/coregraphics-missing.txt; \
		exit 1; \
	fi
endef
SILICA_POST_BUILD_HOOKS += SILICA_CHECK_COREGRAPHICS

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
