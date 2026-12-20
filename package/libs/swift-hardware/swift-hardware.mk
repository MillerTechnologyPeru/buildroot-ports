################################################################################
#
# swift-hardware
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_HARDWARE_VERSION = 88aa9a3eeabdb4e81d5fd93f8bb64ce7e2fa40ec
SWIFT_HARDWARE_SITE = $(call github,PureSwift,swift-hardware,$(SWIFT_HARDWARE_VERSION))
SWIFT_HARDWARE_LICENSE = MIT
SWIFT_HARDWARE_LICENSE_FILES = LICENSE
SWIFT_HARDWARE_DEPENDENCIES = swift-netlink swift-dbus

SWIFT_HARDWARE_LIBRARIES = HardwareKit HardwareKitDBus

$(eval $(swift-cmake-package))
