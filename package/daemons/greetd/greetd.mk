################################################################################
#
# greetd
#
################################################################################

GREETD_VERSION = 0.10.3
# Upstream is sourcehut, whose archive is named for the tag alone.
GREETD_SOURCE = $(GREETD_VERSION).tar.gz
GREETD_SITE = https://git.sr.ht/~kennylevinsen/greetd/archive
GREETD_LICENSE = GPL-3.0-only
GREETD_LICENSE_FILES = LICENSE
GREETD_DEPENDENCIES = linux-pam

# The workspace also holds fakegreet, a test greeter, and inish, a parser the
# daemon uses as a library; only the daemon and its text greeter are built.
GREETD_CARGO_BUILD_OPTS = -p greetd -p agreety

# The greeter runs as this account, never as root. It is in video and input
# for the same reason the gdm account is: the greeter is a Wayland compositor,
# so it needs the seatd socket (seatd -g video) and the input devices.
#
# The home is on the data partition, as gdm's is: an image with a read-only
# root points /var/lib at /data/lib, and mkusers creates a home with
# "mkdir -p" against the target tree, where an absolute symlink would resolve
# outside it.
GREETD_USERS = greeter -1 greeter -1 * /data/lib/greetd - video,input greetd greeter

# Not the systemd unit or the man pages. The configuration, the PAM services
# and the init script are this image's own: they live beside the package.
define GREETD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 \
		$(@D)/target/$(RUSTC_TARGET_NAME)/release/greetd \
		$(TARGET_DIR)/usr/bin/greetd
	$(INSTALL) -D -m 0755 \
		$(@D)/target/$(RUSTC_TARGET_NAME)/release/agreety \
		$(TARGET_DIR)/usr/bin/agreety
	$(INSTALL) -D -m 0644 $(GREETD_PKGDIR)/files/config.toml \
		$(TARGET_DIR)/etc/greetd/config.toml
	$(INSTALL) -D -m 0644 $(GREETD_PKGDIR)/files/greetd.pam \
		$(TARGET_DIR)/etc/pam.d/greetd
	$(INSTALL) -D -m 0644 $(GREETD_PKGDIR)/files/greetd-greeter.pam \
		$(TARGET_DIR)/etc/pam.d/greetd-greeter
endef

define GREETD_INSTALL_INIT_SYSV
	$(INSTALL) -D -m 0755 $(GREETD_PKGDIR)/files/S90greetd \
		$(TARGET_DIR)/etc/init.d/S90greetd
endef

$(eval $(cargo-package))
