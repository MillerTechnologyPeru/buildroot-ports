################################################################################
#
# swift-dbus
#
################################################################################

# Upstream's releases predate its shared-library CMake build; this is master.
SWIFT_DBUS_VERSION = c164e9c7f29f56fc769c9233f03101b4dcbb9f19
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
