################################################################################
#
# swift-binder
#
################################################################################

SWIFT_BINDER_VERSION = 7883c3f55e3ea6e3a906f760f33f1485edeee606
SWIFT_BINDER_SITE = $(call github,PureSwift,Binder,$(SWIFT_BINDER_VERSION))
SWIFT_BINDER_LICENSE = MIT
SWIFT_BINDER_LICENSE_FILES = LICENSE
SWIFT_BINDER_DEPENDENCIES = swift-socket swift-system

SWIFT_BINDER_LIBRARIES = Binder

SWIFT_BINDER_C_MODULES = CBinder

$(eval $(swift-cmake-package))
