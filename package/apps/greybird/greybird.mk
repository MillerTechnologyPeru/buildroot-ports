################################################################################
#
# greybird
#
# The GTK and xfwm4 theme, plus /etc/xdg xfconf channel defaults (xsettings +
# xfwm4) that select it - so a first boot comes up themed without any
# per-user state. A user can still pick another theme; their choice lands
# in ~/.config/xfce4 on the data partition and overrides these.
#
################################################################################

GREYBIRD_VERSION = 3.23.4
GREYBIRD_SITE = $(call github,shimmerproject,Greybird,v$(GREYBIRD_VERSION))
GREYBIRD_LICENSE = GPL-2.0+ or CC-BY-SA-3.0+
GREYBIRD_LICENSE_FILES = LICENSE.GPL LICENSE.CC
# sassc compiles the style sheets, glib-compile-resources bundles them
GREYBIRD_DEPENDENCIES = host-libglib2 host-sassc

define GREYBIRD_INSTALL_XFCONF_DEFAULTS
	$(INSTALL) -D -m 0644 $(GREYBIRD_PKGDIR)/xsettings.xml \
		$(TARGET_DIR)/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml
	$(INSTALL) -D -m 0644 $(GREYBIRD_PKGDIR)/xfwm4.xml \
		$(TARGET_DIR)/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml
endef
GREYBIRD_POST_INSTALL_TARGET_HOOKS += GREYBIRD_INSTALL_XFCONF_DEFAULTS

$(eval $(meson-package))
