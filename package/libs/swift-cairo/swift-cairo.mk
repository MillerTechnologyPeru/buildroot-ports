################################################################################
#
# swift-cairo
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_CAIRO_VERSION = 216c1d9af645349a07debce3284b2a6ccf947f23
SWIFT_CAIRO_SITE = $(call github,PureSwift,Cairo,$(SWIFT_CAIRO_VERSION))
SWIFT_CAIRO_LICENSE = MIT
SWIFT_CAIRO_LICENSE_FILES = LICENSE
SWIFT_CAIRO_DEPENDENCIES = swift-foundation swift-fontconfig swift-freetype cairo freetype

SWIFT_CAIRO_LIBRARIES = Cairo

# Its Swift module is built without library evolution, so whatever imports it
# imports CCairo as well; the project installs it in the resource directory.
SWIFT_CAIRO_C_MODULES = CCairo

$(eval $(swift-cmake-package))
