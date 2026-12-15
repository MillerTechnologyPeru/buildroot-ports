################################################################################
#
# libimobiledevice-glue
#
# Upstream tags releases rarely, so the pin is a commit on master. The
# archive has no .git, so git-version-gen cannot name the version:
# RELEASE_VERSION, the last release in NEWS, does it instead.
#
################################################################################

LIBIMOBILEDEVICE_GLUE_VERSION = 864943c7ad090ca1d90f49d1cd1321a84e9db617
LIBIMOBILEDEVICE_GLUE_SITE = $(call github,libimobiledevice,libimobiledevice-glue,$(LIBIMOBILEDEVICE_GLUE_VERSION))
LIBIMOBILEDEVICE_GLUE_LICENSE = LGPL-2.1+
LIBIMOBILEDEVICE_GLUE_LICENSE_FILES = COPYING
LIBIMOBILEDEVICE_GLUE_INSTALL_STAGING = YES
LIBIMOBILEDEVICE_GLUE_AUTORECONF = YES
LIBIMOBILEDEVICE_GLUE_AUTORECONF_ENV = RELEASE_VERSION=1.3.3
LIBIMOBILEDEVICE_GLUE_DEPENDENCIES = host-pkgconf libplist

$(eval $(autotools-package))
