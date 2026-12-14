################################################################################
#
# swift-fontconfig
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_FONTCONFIG_VERSION = ac756f917bb6ca7169881168a82ed51e7cda04bb
SWIFT_FONTCONFIG_SITE = $(call github,PureSwift,FontConfig,$(SWIFT_FONTCONFIG_VERSION))
SWIFT_FONTCONFIG_LICENSE = MIT
SWIFT_FONTCONFIG_LICENSE_FILES = LICENSE
SWIFT_FONTCONFIG_DEPENDENCIES = swift-foundation fontconfig freetype

SWIFT_FONTCONFIG_LIBRARIES = FontConfig

# Its Swift module is built without library evolution, so whatever imports it
# imports CFontConfig as well; the project installs it in the resource directory.
SWIFT_FONTCONFIG_C_MODULES = CFontConfig

$(eval $(swift-cmake-package))
