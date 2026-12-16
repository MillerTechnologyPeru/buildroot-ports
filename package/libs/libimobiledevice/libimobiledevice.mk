################################################################################
#
# libimobiledevice
#
# Upstream tags releases rarely, so the pin is a commit on master. The
# archive has no .git, so git-version-gen cannot name the version:
# RELEASE_VERSION, the last release in NEWS, does it instead.
#
# TLS is OpenSSL, the default and what the rest of the image uses. The
# Python bindings need host Cython, which Buildroot does not package.
#
################################################################################

LIBIMOBILEDEVICE_VERSION = 844a88b8acaf531c6b80f8163b7a2f7ebb76b200
LIBIMOBILEDEVICE_SITE = $(call github,libimobiledevice,libimobiledevice,$(LIBIMOBILEDEVICE_VERSION))
LIBIMOBILEDEVICE_LICENSE = LGPL-2.1+ (library), GPL-2.0+ (tools)
LIBIMOBILEDEVICE_LICENSE_FILES = COPYING.LESSER COPYING
LIBIMOBILEDEVICE_CPE_ID_VENDOR = libimobiledevice
LIBIMOBILEDEVICE_INSTALL_STAGING = YES
LIBIMOBILEDEVICE_AUTORECONF = YES
LIBIMOBILEDEVICE_AUTORECONF_ENV = RELEASE_VERSION=1.4.0
LIBIMOBILEDEVICE_DEPENDENCIES = \
	host-pkgconf \
	libimobiledevice-glue \
	libplist \
	libtatsu \
	libusbmuxd \
	openssl
LIBIMOBILEDEVICE_CONF_OPTS = \
	--with-openssl \
	--without-cython

ifeq ($(BR2_PACKAGE_READLINE),y)
LIBIMOBILEDEVICE_DEPENDENCIES += readline
LIBIMOBILEDEVICE_CONF_OPTS += --with-readline
else
LIBIMOBILEDEVICE_CONF_OPTS += --without-readline
endif

$(eval $(autotools-package))
