################################################################################
#
# swift-binary-parsing
#
################################################################################

# PureSwift's fork of Apple's swift-binary-parsing, which builds with the
# toolchain's swift-syntax 604; its releases predate its CMake build, so this
# is main.
SWIFT_BINARY_PARSING_VERSION = 18b7885d5c5e341dc4b7006a92a8de398d0cd7de
SWIFT_BINARY_PARSING_SITE = $(call github,PureSwift,swift-binary-parsing,$(SWIFT_BINARY_PARSING_VERSION))
SWIFT_BINARY_PARSING_LICENSE = Apache-2.0
SWIFT_BINARY_PARSING_LICENSE_FILES = LICENSE.txt

# The library; its macros' compiler plugin is not built, as nothing here
# uses the macros.
SWIFT_BINARY_PARSING_LIBRARIES = BinaryParsing

$(eval $(swift-cmake-package))
