################################################################################
#
# swift-netlink
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_NETLINK_VERSION = aeb305e6cc6092a020593201b1d2d5838bd51aa4
SWIFT_NETLINK_SITE = $(call github,PureSwift,Netlink,$(SWIFT_NETLINK_VERSION))
SWIFT_NETLINK_LICENSE = MIT
SWIFT_NETLINK_LICENSE_FILES = LICENSE
SWIFT_NETLINK_DEPENDENCIES = swift-socket

SWIFT_NETLINK_LIBRARIES = Netlink NetlinkGeneric Netlink80211

$(eval $(swift-cmake-package))
