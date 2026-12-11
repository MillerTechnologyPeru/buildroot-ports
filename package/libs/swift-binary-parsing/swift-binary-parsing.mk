################################################################################
#
# swift-binary-parsing
#
################################################################################

# PureSwift's fork of Apple's swift-binary-parsing, which builds with the
# toolchain's swift-syntax 604; its releases predate its CMake build, so this
# is main.
SWIFT_BINARY_PARSING_VERSION = 1a413023b4e37298715c7e897dfd10274cf444ed
SWIFT_BINARY_PARSING_SITE = $(call github,PureSwift,swift-binary-parsing,$(SWIFT_BINARY_PARSING_VERSION))
SWIFT_BINARY_PARSING_LICENSE = Apache-2.0
SWIFT_BINARY_PARSING_LICENSE_FILES = LICENSE.txt

# The library; its macros' compiler plugin is not built, as nothing here
# uses the macros.
SWIFT_BINARY_PARSING_LIBRARIES = BinaryParsing

$(eval $(swift-cmake-package))
