################################################################################
#
# swift-fontconfig
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_FONTCONFIG_VERSION = 4b3deb3f27813369721c4324de825c60f9f63f1d
SWIFT_FONTCONFIG_SITE = $(call github,PureSwift,FontConfig,$(SWIFT_FONTCONFIG_VERSION))
SWIFT_FONTCONFIG_LICENSE = MIT
SWIFT_FONTCONFIG_LICENSE_FILES = LICENSE
SWIFT_FONTCONFIG_DEPENDENCIES = swift-foundation fontconfig freetype

SWIFT_FONTCONFIG_LIBRARIES = FontConfig

# Its Swift module is built without library evolution, so whatever imports it
# imports CFontConfig as well; the project installs it in the resource directory.
SWIFT_FONTCONFIG_C_MODULES = CFontConfig

$(eval $(swift-cmake-package))
