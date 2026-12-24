################################################################################
#
# swift-jpeg
#
################################################################################

# Upstream's releases predate its Swift-library CMake build; this is master.
SWIFT_JPEG_VERSION = 2fcf06cf69addcc5d74582ed1845c1d6488fcf00
SWIFT_JPEG_SITE = $(call github,PureSwift,swift-jpeg,$(SWIFT_JPEG_VERSION))
SWIFT_JPEG_LICENSE = MIT
SWIFT_JPEG_LICENSE_FILES = LICENSE

# The Swift library, not the project's libturbojpeg (SWIFT_JPEG_BUILD_C_ABI).
SWIFT_JPEG_LIBRARIES = JPEG

$(eval $(swift-cmake-package))
