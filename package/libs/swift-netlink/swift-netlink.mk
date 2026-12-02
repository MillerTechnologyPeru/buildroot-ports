################################################################################
#
# swift-netlink
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_NETLINK_VERSION = 8f7a7bf2fc82d363ef64bbd3bbac12da88684c04
SWIFT_NETLINK_SITE = $(call github,PureSwift,Netlink,$(SWIFT_NETLINK_VERSION))
SWIFT_NETLINK_LICENSE = MIT
SWIFT_NETLINK_LICENSE_FILES = LICENSE
SWIFT_NETLINK_DEPENDENCIES = swift-socket

SWIFT_NETLINK_LIBRARIES = Netlink NetlinkGeneric Netlink80211

$(eval $(swift-cmake-package))
