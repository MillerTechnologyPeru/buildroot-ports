################################################################################
#
# libtatsu
#
# Upstream tags releases rarely, so the pin is a commit on master. The
# archive has no .git, so git-version-gen cannot name the version:
# RELEASE_VERSION, the last release in NEWS, does it instead.
#
################################################################################

LIBTATSU_VERSION = 5d31f587710e30a1de07f47e6b5e47badef6b450
LIBTATSU_SITE = $(call github,libimobiledevice,libtatsu,$(LIBTATSU_VERSION))
LIBTATSU_LICENSE = LGPL-2.1+
LIBTATSU_LICENSE_FILES = COPYING
LIBTATSU_INSTALL_STAGING = YES
LIBTATSU_AUTORECONF = YES
LIBTATSU_AUTORECONF_ENV = RELEASE_VERSION=1.1.1
LIBTATSU_DEPENDENCIES = host-pkgconf libcurl libplist

$(eval $(autotools-package))
