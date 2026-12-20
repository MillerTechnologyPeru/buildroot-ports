################################################################################
#
# swift-socket
#
################################################################################

# Upstream's releases predate its CMake build; this is main.
SWIFT_SOCKET_VERSION = c8277623fe513b320bb53b22c113bff114c78258
SWIFT_SOCKET_SITE = $(call github,PureSwift,Socket,$(SWIFT_SOCKET_VERSION))
SWIFT_SOCKET_LICENSE = MIT
SWIFT_SOCKET_LICENSE_FILES = LICENSE
SWIFT_SOCKET_DEPENDENCIES = swift-foundation swift-system

SWIFT_SOCKET_LIBRARIES = Socket

# Socket is built without library evolution, so whatever imports it imports
# CSocket as well; the project installs it in the resource directory.
SWIFT_SOCKET_C_MODULES = CSocket

$(eval $(swift-cmake-package))
