################################################################################
#
# swift-freetype
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_FREETYPE_VERSION = b4a2355aad92042f457057ce38d50108ea395939
SWIFT_FREETYPE_SITE = $(call github,PureSwift,swift-freetype,$(SWIFT_FREETYPE_VERSION))
SWIFT_FREETYPE_LICENSE = MIT
SWIFT_FREETYPE_LICENSE_FILES = LICENSE
SWIFT_FREETYPE_DEPENDENCIES = swift-foundation freetype

SWIFT_FREETYPE_LIBRARIES = FreeTypeSwift

# Its Swift module is built without library evolution, so whatever imports it
# imports CFreeType as well; the project installs it in the resource directory.
SWIFT_FREETYPE_C_MODULES = CFreeType

$(eval $(swift-cmake-package))
