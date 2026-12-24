################################################################################
#
# swift-text
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_TEXT_VERSION = d4887e075764f4c2589bd8098c9ad1f72e47d673
SWIFT_TEXT_SITE = $(call github,PureSwift,swift-text,$(SWIFT_TEXT_VERSION))
SWIFT_TEXT_LICENSE = MIT, Unicode-3.0
SWIFT_TEXT_LICENSE_FILES = LICENSE LICENSE-Unicode.txt
SWIFT_TEXT_DEPENDENCIES = \
	host-pkgconf swift-foundation swift-binary-parsing swift-harfbuzz \
	swift-freetype swift-fontconfig

SWIFT_TEXT_LIBRARIES = SwiftTextFont SwiftText

# SwiftText imports HarfBuzzSwift, FreeTypeSwift and FontConfig, whose C
# modules include the libraries' own headers from their own directories.
SWIFT_TEXT_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2 \
	-Xcc -I$(STAGING_DIR)/usr/include/harfbuzz

$(eval $(swift-cmake-package))
