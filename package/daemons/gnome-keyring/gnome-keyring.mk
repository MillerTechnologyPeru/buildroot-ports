################################################################################
#
# gnome-keyring
#
################################################################################

GNOME_KEYRING_VERSION = 51.1
GNOME_KEYRING_SOURCE = gnome-keyring-$(GNOME_KEYRING_VERSION).tar.xz
GNOME_KEYRING_SITE = https://download.gnome.org/sources/gnome-keyring/51
GNOME_KEYRING_LICENSE = GPL-2.0+ (daemon), LGPL-2.1+ (libraries)
GNOME_KEYRING_LICENSE_FILES = COPYING COPYING.LIB
GNOME_KEYRING_DEPENDENCIES = \
	host-pkgconf \
	host-libglib2 \
	libglib2 \
	gcr3 \
	libgcrypt \
	p11-kit

# OpenRC, not systemd: the daemon is started from the login profile (see
# gnome-keyring.sh) rather than by socket activation. No SSH agent, which
# needs ssh-agent at build time, and no man page, which needs xsltproc.
GNOME_KEYRING_CONF_OPTS = \
	-Ddebug-mode=false \
	-Dmanpage=false \
	-Dselinux=disabled \
	-Dssh-agent=false \
	-Dsystemd=disabled

ifeq ($(BR2_PACKAGE_LIBCAP_NG),y)
GNOME_KEYRING_CONF_OPTS += -Dlibcap-ng=enabled
GNOME_KEYRING_DEPENDENCIES += libcap-ng
else
GNOME_KEYRING_CONF_OPTS += -Dlibcap-ng=disabled
endif

# pam_gnome_keyring unlocks the keyring with the login password, for
# images that log in through PAM.
ifeq ($(BR2_PACKAGE_LINUX_PAM),y)
GNOME_KEYRING_CONF_OPTS += -Dpam=true
GNOME_KEYRING_DEPENDENCIES += linux-pam
else
GNOME_KEYRING_CONF_OPTS += -Dpam=false
endif

define GNOME_KEYRING_INSTALL_PROFILE
	$(INSTALL) -D -m 0644 $(GNOME_KEYRING_PKGDIR)/gnome-keyring.sh \
		$(TARGET_DIR)/etc/profile.d/gnome-keyring.sh
endef
GNOME_KEYRING_POST_INSTALL_TARGET_HOOKS += GNOME_KEYRING_INSTALL_PROFILE

$(eval $(meson-package))
