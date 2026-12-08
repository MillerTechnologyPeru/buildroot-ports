################################################################################
#
# swift-dbus
#
################################################################################

# Upstream's releases predate its shared-library CMake build; this is master.
SWIFT_DBUS_VERSION = 4adea5311a3a10b502674ad7fa11fa5666f408ae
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
