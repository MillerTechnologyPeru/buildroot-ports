################################################################################
#
# usbmuxd-qemu
#
# Chestnut's USB bridge: usbmuxd with a backend that speaks to the engine's
# emulated USB port over a socket instead of to libusb devices. The app
# starts one per running device, as the user, for app installs, the Legacy
# Store and file access; it is never installed as the system's usbmuxd.
#
# The backend lives on the idle-poll branch of samhenrigold's fork (master
# is upstream usbmuxd without it), and Chestnut's recipe
# (Linux/packaging/build-mobile-deps.py) builds that branch's head, so the
# pin is that branch's head rather than the default branch's. Chestnut's
# three patches for the daemon are carried here as Buildroot patches.
#
# The recipe also patches its private libimobiledevice (SSLv3 for iPhone OS
# 1.x lockdown, no ECDHE for iOS 5.0 beta 1, reply size limits) and libplist
# (binary plist size limits). This links the image's libimobiledevice and
# libplist, which lack those patches, so the bridge's pairing with iPhone
# OS 1.x devices is expected to fail; later systems take TLS 1.0.
#
# The archive has no .git, so git-version-gen cannot name the version:
# RELEASE_VERSION, the last release in NEWS, does it instead.
#
################################################################################

USBMUXD_QEMU_VERSION = 5cb90897479b9021a69db9698fea071ef7b2eceb
USBMUXD_QEMU_SITE = $(call github,samhenrigold,usbmuxd,$(USBMUXD_QEMU_VERSION))
USBMUXD_QEMU_LICENSE = GPL-2.0 or GPL-3.0
USBMUXD_QEMU_LICENSE_FILES = COPYING.GPLv2 COPYING.GPLv3
USBMUXD_QEMU_AUTORECONF = YES
USBMUXD_QEMU_AUTORECONF_ENV = RELEASE_VERSION=1.1.1
USBMUXD_QEMU_DEPENDENCIES = \
	host-pkgconf \
	libimobiledevice \
	libimobiledevice-glue \
	libplist \
	libusb

# Preflight pairs the emulated device through libimobiledevice, as the
# recipe builds it. Units and udev rules are not wanted: nothing but the
# app starts this daemon.
USBMUXD_QEMU_CONF_OPTS = \
	--with-preflight \
	--without-systemd \
	--with-systemdsystemunitdir=no \
	--with-udevrulesdir=/lib/udev/rules.d

# Only the executable, under the name and in the folder the app looks for
# (lighttouch_core::paths::Resources::usbmuxd).
define USBMUXD_QEMU_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/src/usbmuxd \
		$(TARGET_DIR)/usr/lib/lighttouch/usbmuxd-qemu
endef

$(eval $(autotools-package))
