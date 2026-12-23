################################################################################
#
# swift-jpeg
#
################################################################################

# Upstream's releases predate its Swift-library CMake build; this is master.
SWIFT_JPEG_VERSION = 4ecdf8d1913c41fe103c2ff034c582f34710e315
SWIFT_JPEG_SITE = $(call github,PureSwift,swift-jpeg,$(SWIFT_JPEG_VERSION))
SWIFT_JPEG_LICENSE = MIT
SWIFT_JPEG_LICENSE_FILES = LICENSE

# The Swift library, not the project's libturbojpeg (SWIFT_JPEG_BUILD_C_ABI).
SWIFT_JPEG_LIBRARIES = JPEG

$(eval $(swift-cmake-package))
