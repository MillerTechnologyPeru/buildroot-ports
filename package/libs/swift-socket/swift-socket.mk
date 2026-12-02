################################################################################
#
# swift-socket
#
################################################################################

# Upstream's releases predate its CMake build; this is main.
SWIFT_SOCKET_VERSION = 90bb82a45b323278d1a7b921d09b3eaaccf3f74e
SWIFT_SOCKET_SITE = $(call github,PureSwift,Socket,$(SWIFT_SOCKET_VERSION))
SWIFT_SOCKET_LICENSE = MIT
SWIFT_SOCKET_LICENSE_FILES = LICENSE
SWIFT_SOCKET_DEPENDENCIES = swift-foundation swift-system

SWIFT_SOCKET_LIBRARIES = Socket

# Socket is built without library evolution, so whatever imports it imports
# CSocket as well; the project installs it in the resource directory.
SWIFT_SOCKET_C_MODULES = CSocket

$(eval $(swift-cmake-package))
