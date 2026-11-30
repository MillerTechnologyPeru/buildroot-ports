################################################################################
#
# gcr3
#
# The 3.x line of GCR, parallel-installable with GCR 4 (gcr4, and
# Buildroot's gcr): GNOME Keyring needs its gck-1 and gcr-base-3.
#
################################################################################

GCR3_VERSION = 3.41.2
GCR3_SOURCE = gcr-$(GCR3_VERSION).tar.xz
GCR3_SITE = https://download.gnome.org/sources/gcr/3.41
GCR3_LICENSE = LGPL-2.0+
GCR3_LICENSE_FILES = COPYING
GCR3_INSTALL_STAGING = YES
GCR3_DEPENDENCIES = host-pkgconf host-libglib2 libglib2 p11-kit libgcrypt

# gpg_path names the gpg the importer runs; left empty, meson.build looks
# for one on the build machine instead. No SSH agent (that is GCR 4's),
# no systemd, and no GIR or Vala bindings, which nothing here uses.
GCR3_CONF_OPTS = \
	-Dgpg_path=/usr/bin/gpg \
	-Dgtk_doc=false \
	-Dintrospection=false \
	-Dssh_agent=false \
	-Dsystemd=disabled

ifeq ($(BR2_PACKAGE_LIBGTK3),y)
GCR3_CONF_OPTS += -Dgtk=true
GCR3_DEPENDENCIES += libgtk3
else
GCR3_CONF_OPTS += -Dgtk=false
endif

$(eval $(meson-package))
