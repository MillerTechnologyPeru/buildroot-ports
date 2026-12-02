################################################################################
#
# swift-webkit
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_WEBKIT_VERSION = 5464f5c80f9ac079bfccb467101b7704bc780b9d
SWIFT_WEBKIT_SITE = $(call github,PureSwift,WebKit,$(SWIFT_WEBKIT_VERSION))
SWIFT_WEBKIT_LICENSE = MIT
SWIFT_WEBKIT_LICENSE_FILES = LICENSE
SWIFT_WEBKIT_DEPENDENCIES = swift-foundation cacao

# WPE WebKit itself is opened when a program runs.
SWIFT_WEBKIT_LIBRARIES = WPEWebKit CacaoWebKit

# Loading Cacao's modules loads Silica's Cairo modules, whose headers cairo
# and FreeType install in their own directories.
SWIFT_WEBKIT_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/cairo \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2

$(eval $(swift-cmake-package))
