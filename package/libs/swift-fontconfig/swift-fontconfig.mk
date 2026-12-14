################################################################################
#
# swift-fontconfig
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_FONTCONFIG_VERSION = 8c5d0f6c7b1db587cf8d13a27f5a89d1e5137d32
SWIFT_FONTCONFIG_SITE = $(call github,PureSwift,FontConfig,$(SWIFT_FONTCONFIG_VERSION))
SWIFT_FONTCONFIG_LICENSE = MIT
SWIFT_FONTCONFIG_LICENSE_FILES = LICENSE
SWIFT_FONTCONFIG_DEPENDENCIES = swift-foundation fontconfig freetype

SWIFT_FONTCONFIG_LIBRARIES = FontConfig

# Its Swift module is built without library evolution, so whatever imports it
# imports CFontConfig as well; the project installs it in the resource directory.
SWIFT_FONTCONFIG_C_MODULES = CFontConfig

$(eval $(swift-cmake-package))
