################################################################################
#
# libusbmuxd
#
# Upstream tags releases rarely, so the pin is a commit on master. The
# archive has no .git, so git-version-gen cannot name the version:
# RELEASE_VERSION, the last release in NEWS, does it instead.
#
################################################################################

LIBUSBMUXD_VERSION = 9e277ffea2f43d95e1c39af5a181958547b88592
LIBUSBMUXD_SITE = $(call github,libimobiledevice,libusbmuxd,$(LIBUSBMUXD_VERSION))
LIBUSBMUXD_LICENSE = LGPL-2.1+ (library), GPL-2.0 (iproxy, inetcat)
LIBUSBMUXD_LICENSE_FILES = COPYING
LIBUSBMUXD_INSTALL_STAGING = YES
LIBUSBMUXD_AUTORECONF = YES
LIBUSBMUXD_AUTORECONF_ENV = RELEASE_VERSION=2.1.1
LIBUSBMUXD_DEPENDENCIES = host-pkgconf libimobiledevice-glue libplist

$(eval $(autotools-package))
