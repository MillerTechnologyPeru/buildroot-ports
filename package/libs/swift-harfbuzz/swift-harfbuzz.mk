################################################################################
#
# swift-harfbuzz
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_HARFBUZZ_VERSION = 16dd72739792bb41a1b5b7a0c236f37d75b55135
SWIFT_HARFBUZZ_SITE = $(call github,PureSwift,swift-harfbuzz,$(SWIFT_HARFBUZZ_VERSION))
SWIFT_HARFBUZZ_LICENSE = MIT
SWIFT_HARFBUZZ_LICENSE_FILES = LICENSE
SWIFT_HARFBUZZ_DEPENDENCIES = swift-foundation harfbuzz

SWIFT_HARFBUZZ_LIBRARIES = HarfBuzzSwift

# Its Swift module is built without library evolution, so whatever imports it
# imports CHarfBuzz as well; the project installs it in the resource directory.
SWIFT_HARFBUZZ_C_MODULES = CHarfBuzz

$(eval $(swift-cmake-package))
