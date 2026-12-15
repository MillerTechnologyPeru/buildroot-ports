################################################################################
#
# usbmuxd
#
# Upstream tags releases rarely, so the pin is a commit on master. The
# archive has no .git, so git-version-gen cannot name the version:
# RELEASE_VERSION, the last release in NEWS, does it instead.
#
# There is no systemd, so the udev rule starts the daemon itself
# ("usbmuxd --user usbmux --udev") when a device appears; no init script
# is needed. With libimobiledevice it also runs the preflight worker, which
# pairs a newly connected device.
#
################################################################################

USBMUXD_VERSION = 78a75a31a6c016782a7aeb82cc14b331a7adbc83
USBMUXD_SITE = $(call github,libimobiledevice,usbmuxd,$(USBMUXD_VERSION))
USBMUXD_LICENSE = GPL-2.0 or GPL-3.0
USBMUXD_LICENSE_FILES = COPYING.GPLv2 COPYING.GPLv3
USBMUXD_CPE_ID_VENDOR = libimobiledevice
USBMUXD_AUTORECONF = YES
USBMUXD_AUTORECONF_ENV = RELEASE_VERSION=1.1.1
USBMUXD_DEPENDENCIES = \
	host-pkgconf \
	libimobiledevice \
	libimobiledevice-glue \
	libplist \
	libusb \
	udev
USBMUXD_CONF_OPTS = \
	--with-preflight \
	--with-udev \
	--with-udevrulesdir=/lib/udev/rules.d \
	--without-systemd

# The daemon drops to this user; the udev rule makes it the owner of the
# device node.
define USBMUXD_USERS
	usbmux -1 usbmux -1 * /var/lib/lockdown - - usbmuxd
endef

$(eval $(autotools-package))
