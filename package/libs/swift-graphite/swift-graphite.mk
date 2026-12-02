################################################################################
#
# swift-graphite
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_GRAPHITE_VERSION = 65cea8a1e652df180dfa86dc3fbb55a1bd240c4e
SWIFT_GRAPHITE_SITE = $(call github,PureSwift,Graphite,$(SWIFT_GRAPHITE_VERSION))
SWIFT_GRAPHITE_LICENSE = MIT
SWIFT_GRAPHITE_LICENSE_FILES = LICENSE
SWIFT_GRAPHITE_DEPENDENCIES = swift-foundation swift-system swift-freetype

# A library per Toolbox manager, and the umbrella, as Package.swift has them.
SWIFT_GRAPHITE_LIBRARIES = \
	Graphite GraphiteCore GraphiteTasks GraphiteFiles GraphiteResources \
	GraphiteEvents GraphiteAutomation Graphite2D GraphiteText GraphiteSound \
	GraphiteWindows GraphiteMenus GraphiteControls GraphiteDialogs \
	GraphiteMemory GraphiteMixedMode

SWIFT_GRAPHITE_CONF_OPTS = -DGRAPHITE_FREETYPE=ON

# Graphite's windows on screen, through Cacao. Loading Cacao's modules loads
# Silica's Cairo modules, whose headers cairo and FreeType install in their
# own directories.
ifeq ($(BR2_PACKAGE_SWIFT_GRAPHITE_CACAO),y)
SWIFT_GRAPHITE_DEPENDENCIES += cacao
SWIFT_GRAPHITE_LIBRARIES += GraphiteCacaoRenderer GraphiteCacaoHost
SWIFT_GRAPHITE_CONF_OPTS += -DGRAPHITE_BUILD_CACAO=ON
SWIFT_GRAPHITE_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/cairo \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2
else
SWIFT_GRAPHITE_CONF_OPTS += -DGRAPHITE_BUILD_CACAO=OFF
endif

$(eval $(swift-cmake-package))
