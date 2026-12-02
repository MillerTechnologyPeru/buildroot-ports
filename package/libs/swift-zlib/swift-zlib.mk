################################################################################
#
# swift-zlib
#
################################################################################

# Upstream's releases predate its Swift-library CMake build; this is master.
SWIFT_ZLIB_VERSION = 713785f0bb419a2054c060b3009c1de66781ffe0
SWIFT_ZLIB_SITE = $(call github,PureSwift,swift-zlib,$(SWIFT_ZLIB_VERSION))
SWIFT_ZLIB_LICENSE = MIT
SWIFT_ZLIB_LICENSE_FILES = LICENSE

# The Swift libraries, not the project's libz.so.1 (SWIFTZLIB_BUILD_C_ABI).
SWIFT_ZLIB_LIBRARIES = LZ77 Zlib GZip

$(eval $(swift-cmake-package))
