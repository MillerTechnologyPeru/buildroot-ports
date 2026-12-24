################################################################################
#
# wlmaker
#
################################################################################

WLMAKER_VERSION = 0.8.1
# The release tarball, unlike the tag's archive, carries the submodules
# wlmaker builds in tree: libbase and inih.
WLMAKER_SITE = https://github.com/phkaeser/wlmaker/releases/download/v$(WLMAKER_VERSION)
WLMAKER_LICENSE = Apache-2.0
WLMAKER_LICENSE_FILES = LICENSE
WLMAKER_DEPENDENCIES = \
	host-bison host-flex host-pkgconf host-wayland \
	cairo libxcb libxdg-basedir libxkbcommon wayland wayland-protocols wlroots

# Its CMakeLists.txt refuses to configure in the source directory.
WLMAKER_SUPPORTS_IN_SOURCE_BUILD = NO

# config_OPTIM off would append -O0 after Buildroot's flags, and
# config_DEBUG adds -ggdb and wlmaker's debug-only checks. Doxygen, when the
# build machine has it, would build the manual too.
WLMAKER_CONF_OPTS = \
	-DBUILD_TESTING=OFF \
	-Dconfig_DEBUG=OFF \
	-Dconfig_OPTIM=ON \
	-DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=TRUE

# wlmaker builds its X11 support whenever it finds Xwayland, and that support
# calls wlroots' Xwayland API, so it waits for Xwayland only when wlroots has
# it (which selects xwayland).
ifeq ($(BR2_PACKAGE_WLROOTS_XWAYLAND),y)
WLMAKER_DEPENDENCIES += xwayland
endif

ifeq ($(BR2_PACKAGE_LIBINPUT),y)
WLMAKER_DEPENDENCIES += libinput
endif

ifeq ($(BR2_PACKAGE_LIBBACKTRACE),y)
WLMAKER_DEPENDENCIES += libbacktrace
endif

# The dock's Files and Browser launchers take their icons from the
# elementary theme, as the image renders it; without the theme they have
# the terminal's.
ifeq ($(BR2_PACKAGE_ELEMENTARY_ICON_THEME),y)
WLMAKER_DEPENDENCIES += elementary-icon-theme
WLMAKER_FILES_ICON = $(TARGET_DIR)/usr/share/icons/elementary/apps/64/system-file-manager.png
WLMAKER_BROWSER_ICON = $(TARGET_DIR)/usr/share/icons/elementary/categories/64/applications-internet.png
else
WLMAKER_FILES_ICON = $(@D)/share/wlmaker/icons/terminal-56x56.png
WLMAKER_BROWSER_ICON = $(@D)/share/wlmaker/icons/terminal-56x56.png
endif

define WLMAKER_INSTALL_DOCK_ICONS
	$(INSTALL) -D -m 0644 $(WLMAKER_FILES_ICON) \
		$(TARGET_DIR)/usr/share/wlmaker/icons/files-56x56.png
	$(INSTALL) -D -m 0644 $(WLMAKER_BROWSER_ICON) \
		$(TARGET_DIR)/usr/share/wlmaker/icons/browser-56x56.png
endef
WLMAKER_POST_INSTALL_TARGET_HOOKS += WLMAKER_INSTALL_DOCK_ICONS

$(eval $(cmake-package))
