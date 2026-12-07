################################################################################
#
# swift-math
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_MATH_VERSION = b6c70e0d55852876fb12223d3a76773fd3f56576
SWIFT_MATH_SITE = $(call github,PureSwift,swift-math,$(SWIFT_MATH_VERSION))
SWIFT_MATH_LICENSE = MIT
SWIFT_MATH_LICENSE_FILES = LICENSE

# SwiftMath imports nothing, so there is nothing to depend on but Swift.
SWIFT_MATH_LIBRARIES = SwiftMath

$(eval $(swift-cmake-package))
