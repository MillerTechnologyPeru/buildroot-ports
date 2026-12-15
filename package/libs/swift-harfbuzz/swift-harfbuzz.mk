################################################################################
#
# swift-harfbuzz
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_HARFBUZZ_VERSION = 0c13e321d437bc43dbc3d66269ba08409565a455
SWIFT_HARFBUZZ_SITE = $(call github,PureSwift,swift-harfbuzz,$(SWIFT_HARFBUZZ_VERSION))
SWIFT_HARFBUZZ_LICENSE = MIT
SWIFT_HARFBUZZ_LICENSE_FILES = LICENSE
SWIFT_HARFBUZZ_DEPENDENCIES = swift-foundation harfbuzz

SWIFT_HARFBUZZ_LIBRARIES = HarfBuzzSwift

# Its Swift module is built without library evolution, so whatever imports it
# imports CHarfBuzz as well; the project installs it in the resource directory.
SWIFT_HARFBUZZ_C_MODULES = CHarfBuzz

$(eval $(swift-cmake-package))
