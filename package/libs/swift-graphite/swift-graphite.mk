################################################################################
#
# swift-graphite
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_GRAPHITE_VERSION = 1bb80f99802cab3803492fcdae7a89a9001f3b47
SWIFT_GRAPHITE_SITE = $(call github,PureSwift,Graphite,$(SWIFT_GRAPHITE_VERSION))
SWIFT_GRAPHITE_LICENSE = MIT
SWIFT_GRAPHITE_LICENSE_FILES = LICENSE
SWIFT_GRAPHITE_DEPENDENCIES = swift-foundation swift-system swift-freetype

# A library per Toolbox manager, and the umbrella, as Package.swift has them.
SWIFT_GRAPHITE_LIBRARIES = \
	Graphite GraphiteCore GraphiteTasks GraphiteFiles GraphiteResources \
	GraphiteEvents GraphiteAutomation Graphite2D GraphiteText GraphiteSound \
	GraphiteWindows GraphiteMenus GraphiteControls GraphiteViews GraphiteAppearance GraphiteDialogs \
	GraphiteMemory GraphiteMixedMode

SWIFT_GRAPHITE_CONF_OPTS = -DGRAPHITE_FREETYPE=ON

# FreeTypeSwift's C module includes <ft2build.h>, which FreeType installs
# under include/freetype2.
SWIFT_GRAPHITE_SWIFT_FLAGS = -Xcc -I$(STAGING_DIR)/usr/include/freetype2

# Graphite's windows on screen, through Cacao. Loading Cacao's modules loads
# Silica's Cairo modules, whose headers cairo and FreeType install in their
# own directories.
ifeq ($(BR2_PACKAGE_SWIFT_GRAPHITE_CACAO),y)
SWIFT_GRAPHITE_DEPENDENCIES += cacao
SWIFT_GRAPHITE_LIBRARIES += GraphiteCacaoRenderer GraphiteCacaoHost
SWIFT_GRAPHITE_CONF_OPTS += -DGRAPHITE_BUILD_CACAO=ON
SWIFT_GRAPHITE_SWIFT_FLAGS += -Xcc -I$(STAGING_DIR)/usr/include/cairo
else
SWIFT_GRAPHITE_CONF_OPTS += -DGRAPHITE_BUILD_CACAO=OFF
endif

# libQuickDraw: QuickDraw's C API over Graphite2D, which the project installs
# in /usr/lib, with its headers in /usr/include/QuickDraw.
ifeq ($(BR2_PACKAGE_SWIFT_GRAPHITE_QUICKDRAW),y)
SWIFT_GRAPHITE_CONF_OPTS += -DGRAPHITE_BUILD_QUICKDRAW=ON
define SWIFT_GRAPHITE_INSTALL_QUICKDRAW
	cp -a $(STAGING_DIR)/usr/lib/libQuickDraw.so* $(TARGET_DIR)/usr/lib/
endef
SWIFT_GRAPHITE_POST_INSTALL_TARGET_HOOKS += SWIFT_GRAPHITE_INSTALL_QUICKDRAW
else
SWIFT_GRAPHITE_CONF_OPTS += -DGRAPHITE_BUILD_QUICKDRAW=OFF
endif

$(eval $(swift-cmake-package))
