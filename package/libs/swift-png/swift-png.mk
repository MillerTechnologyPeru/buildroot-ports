################################################################################
#
# swift-png
#
################################################################################

# Upstream's releases predate its Swift-library CMake build; this is master.
SWIFT_PNG_VERSION = 59e66bbb751c0c9d192ea5cc267d7257926e4c11
SWIFT_PNG_SITE = $(call github,PureSwift,swift-png,$(SWIFT_PNG_VERSION))
SWIFT_PNG_LICENSE = MIT
SWIFT_PNG_LICENSE_FILES = LICENSE
SWIFT_PNG_DEPENDENCIES = swift-zlib

# The Swift library, not the project's libpng16 (SPNG_BUILD_C_ABI),
# compressing with swift-zlib.
SWIFT_PNG_LIBRARIES = PNG

# PNG is built without library evolution, so whatever imports it imports
# CChecksum as well; the project installs it in the resource directory.
SWIFT_PNG_C_MODULES = CChecksum

$(eval $(swift-cmake-package))
