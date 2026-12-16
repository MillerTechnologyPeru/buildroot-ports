################################################################################
#
# swift-hardware
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_HARDWARE_VERSION = fd5ff5397ad19b48dad179d141cc28633ab7a75c
SWIFT_HARDWARE_SITE = $(call github,PureSwift,swift-hardware,$(SWIFT_HARDWARE_VERSION))
SWIFT_HARDWARE_LICENSE = MIT
SWIFT_HARDWARE_LICENSE_FILES = LICENSE
SWIFT_HARDWARE_DEPENDENCIES = swift-netlink swift-dbus

SWIFT_HARDWARE_LIBRARIES = HardwareKit HardwareKitDBus

$(eval $(swift-cmake-package))
