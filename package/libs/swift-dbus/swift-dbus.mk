################################################################################
#
# swift-dbus
#
################################################################################

# Upstream's releases predate its shared-library CMake build; this is master.
SWIFT_DBUS_VERSION = 912e52a65ed4464e71d6a2748a34e64169d9d766
SWIFT_DBUS_SITE = $(call github,PureSwift,DBus,$(SWIFT_DBUS_VERSION))
SWIFT_DBUS_LICENSE = MIT
SWIFT_DBUS_LICENSE_FILES = LICENSE
SWIFT_DBUS_DEPENDENCIES = swift-socket

# DBus, and a library per service client, as Package.swift has them.
SWIFT_DBUS_LIBRARIES = \
	DBus BlueZ NetworkManager UPower Login1 ScreenSaver Avahi \
	SecretService DesktopNotifications StatusNotifier FreedesktopPortal \
	MPRIS Polkit UDisks2

$(eval $(swift-cmake-package))
