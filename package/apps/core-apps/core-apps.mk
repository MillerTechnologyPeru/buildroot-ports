################################################################################
#
# core-apps
#
################################################################################

# Upstream has no releases; this is master.
CORE_APPS_VERSION = d1208c37036e7e7f4e5410d0bd2c034632150b6d
CORE_APPS_SITE = $(call github,MillerTechnologyPeru,swift-linux-core-apps,$(CORE_APPS_VERSION))
CORE_APPS_LICENSE = MIT
CORE_APPS_LICENSE_FILES = LICENSE
CORE_APPS_DEPENDENCIES = cacao swift-dbus swift-fontconfig

# The programs build as the Native flavor, on Cacao; their modules link into
# them, so nothing is installed for the compiler.
CORE_APPS_INSTALL_STAGING = YES

CORE_APPS_CONF_OPTS = \
	-DCOREAPPS_BUILD_CALCULATOR=$(if $(BR2_PACKAGE_CORE_APPS_CALCULATOR),ON,OFF) \
	-DCOREAPPS_BUILD_FILES=$(if $(BR2_PACKAGE_CORE_APPS_FILES),ON,OFF) \
	-DCOREAPPS_BUILD_SOFTWARE=$(if $(BR2_PACKAGE_CORE_APPS_SOFTWARE),ON,OFF) \
	-DCOREAPPS_BUILD_SETTINGS=$(if $(BR2_PACKAGE_CORE_APPS_SETTINGS),ON,OFF) \
	-DCOREAPPS_BUILD_FONT_BOOK=$(if $(BR2_PACKAGE_CORE_APPS_FONT_BOOK),ON,OFF)

# The bundles go on the root filesystem, under /usr/lib/linux-app, where
# LinuxAppRuntime's runner looks for installed apps, each with its launcher in
# /usr/bin and its desktop entry in /usr/share/applications, which the dock
# and menu bar list, and Files' registrations as the desktop's file chooser. The
# project's install rules put them in staging.
define CORE_APPS_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/lib/linux-app $(TARGET_DIR)/usr/bin \
		$(TARGET_DIR)/usr/share/applications
	cp -a $(STAGING_DIR)/usr/lib/linux-app/org.pureswift.*.app \
		$(TARGET_DIR)/usr/lib/linux-app/
	cp -a $(STAGING_DIR)/usr/share/applications/org.pureswift.*.desktop \
		$(TARGET_DIR)/usr/share/applications/
	$(if $(BR2_PACKAGE_CORE_APPS_CALCULATOR),\
		ln -sf ../lib/linux-app/org.pureswift.calculator.app/run.sh \
			$(TARGET_DIR)/usr/bin/calculator)
	$(if $(BR2_PACKAGE_CORE_APPS_FILES),\
		ln -sf ../lib/linux-app/org.pureswift.files.app/run.sh \
			$(TARGET_DIR)/usr/bin/files; \
		$(INSTALL) -D -m 0644 \
			$(STAGING_DIR)/usr/share/dbus-1/services/org.freedesktop.impl.portal.desktop.cacao.files.service \
			$(TARGET_DIR)/usr/share/dbus-1/services/org.freedesktop.impl.portal.desktop.cacao.files.service; \
		$(INSTALL) -D -m 0644 \
			$(STAGING_DIR)/usr/share/xdg-desktop-portal/portals/cacao-files.portal \
			$(TARGET_DIR)/usr/share/xdg-desktop-portal/portals/cacao-files.portal)
	$(if $(BR2_PACKAGE_CORE_APPS_SOFTWARE),\
		ln -sf ../lib/linux-app/org.pureswift.software.app/run.sh \
			$(TARGET_DIR)/usr/bin/software)
	$(if $(BR2_PACKAGE_CORE_APPS_SETTINGS),\
		ln -sf ../lib/linux-app/org.pureswift.settings.app/run.sh \
			$(TARGET_DIR)/usr/bin/settings)
	$(if $(BR2_PACKAGE_CORE_APPS_FONT_BOOK),\
		ln -sf ../lib/linux-app/org.pureswift.fontbook.app/run.sh \
			$(TARGET_DIR)/usr/bin/font-book)
endef

$(eval $(swift-cmake-package))
