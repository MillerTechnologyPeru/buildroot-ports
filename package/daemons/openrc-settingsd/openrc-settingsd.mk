################################################################################
#
# openrc-settingsd
#
################################################################################

OPENRC_SETTINGSD_VERSION = 47834853c8b176e8a4216637ebeb66cd0a11a93d
OPENRC_SETTINGSD_SITE = https://gitlab.nura.eco/nura/openrc-settingsd/-/archive/$(OPENRC_SETTINGSD_VERSION)
OPENRC_SETTINGSD_LICENSE = GPL-2.0+
OPENRC_SETTINGSD_LICENSE_FILES = COPYING
OPENRC_SETTINGSD_DEPENDENCIES = host-libglib2 host-pkgconf dbus libglib2 polkit

# Not built against OpenRC: Buildroot installs no librc to staging, and the
# daemon only uses it to mark its own rc service started and to switch an rc
# NTP service, neither of which these images use. env-update is Gentoo's.
#
# The state goes to the data partition: /etc is read-only, and timedated
# replaces localtime outright, so symlinks from /etc are not enough (0001).
# /etc/localtime and /etc/timezone already point at these two, and
# S16hostname reads the hostname and machine-info at boot.
OPENRC_SETTINGSD_CONF_OPTS = \
	-Dopenrc=disabled \
	-Denv-update= \
	-Dhostname-file=/data/lib/hostname \
	-Dmachine-info-file=/data/lib/machine-info \
	-Dtimezone-file=/data/lib/timezone \
	-Dlocaltime-file=/data/lib/localtime

# The OpenRC script and its conf.d are for a system whose services are all
# OpenRC's; here dbus is a SysV script, which the OpenRC one's "need dbus"
# cannot see. S31openrc-settingsd starts the daemon instead. The D-Bus
# activation files go too, as Alpine removes them: they run the daemon with
# --update-rc-status, an option it only has when built against OpenRC, so an
# activated start would fail.
define OPENRC_SETTINGSD_REMOVE_OPENRC_SCRIPT
	rm -f $(TARGET_DIR)/etc/init.d/openrc-settingsd \
		$(TARGET_DIR)/etc/conf.d/openrc-settingsd \
		$(TARGET_DIR)/usr/share/dbus-1/system-services/org.freedesktop.hostname1.service \
		$(TARGET_DIR)/usr/share/dbus-1/system-services/org.freedesktop.locale1.service \
		$(TARGET_DIR)/usr/share/dbus-1/system-services/org.freedesktop.timedate1.service
endef
OPENRC_SETTINGSD_POST_INSTALL_TARGET_HOOKS += OPENRC_SETTINGSD_REMOVE_OPENRC_SCRIPT

define OPENRC_SETTINGSD_INSTALL_INIT_SYSV
	$(INSTALL) -D -m 0755 $(OPENRC_SETTINGSD_PKGDIR)/files/S31openrc-settingsd \
		$(TARGET_DIR)/etc/init.d/S31openrc-settingsd
endef

$(eval $(meson-package))
