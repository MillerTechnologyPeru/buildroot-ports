################################################################################
#
# core-apps
#
################################################################################

# Upstream has no releases; this is master.
CORE_APPS_VERSION = 6961d3410fc964721ada405d32c456bffb839d83
CORE_APPS_SITE = $(call github,MillerTechnologyPeru,swift-linux-core-apps,$(CORE_APPS_VERSION))
CORE_APPS_LICENSE = MIT
CORE_APPS_LICENSE_FILES = LICENSE
CORE_APPS_DEPENDENCIES = cacao swift-dbus swift-fontconfig swift-hardware

# The programs build as the Native flavor, on Cacao; their modules link into
# them, so nothing is installed for the compiler.
CORE_APPS_INSTALL_STAGING = YES

# SettingsCore imports HardwareKit, whose module refers to the C volumes
# module swift-hardware stages in the resource directory, beside the Swift
# modules, where the compiler does not look for a module map.
CORE_APPS_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/lib/swift/$(SWIFT_LIB_SUBDIR)/$(SWIFT_TARGET_ARCH)/CHardwareVolumes

# Calculator is a guest (below), not one of the programs.
CORE_APPS_CONF_OPTS = \
	-DCOREAPPS_BUILD_CALCULATOR=OFF \
	-DCOREAPPS_BUILD_FILES=$(if $(BR2_PACKAGE_CORE_APPS_FILES),ON,OFF) \
	-DCOREAPPS_BUILD_SOFTWARE=$(if $(BR2_PACKAGE_CORE_APPS_SOFTWARE),ON,OFF) \
	-DCOREAPPS_BUILD_SETTINGS=$(if $(BR2_PACKAGE_CORE_APPS_SETTINGS),ON,OFF) \
	-DCOREAPPS_BUILD_FONT_BOOK=$(if $(BR2_PACKAGE_CORE_APPS_FONT_BOOK),ON,OFF) \
	-DCOREAPPS_BUILD_SYSTEM_MONITOR=$(if $(BR2_PACKAGE_CORE_APPS_SYSTEM_MONITOR),ON,OFF) \
	-DCOREAPPS_BUILD_BROWSER=$(if $(BR2_PACKAGE_CORE_APPS_BROWSER),ON,OFF) \
	-DCOREAPPS_BUILD_SCREENSHOT=$(if $(BR2_PACKAGE_CORE_APPS_SCREENSHOT),ON,OFF)

# Browser's pages are WPE WebKit's, through CacaoWebKit, which opens WPE
# WebKit when the program runs.
ifeq ($(BR2_PACKAGE_CORE_APPS_BROWSER),y)
CORE_APPS_DEPENDENCIES += swift-webkit wpewebkit
endif

# Calculator is an AppRuntime guest, which LinuxAppRuntime's runner runs:
# Embedded Swift in a sandboxed bundle. AppRuntime's guest.py builds its
# bundle from this source and AppRuntime's, offline, with the macro plugins
# host-app-runtime-macros built, for the one architecture the image runs:
# no App.wasm, which needs a wasm SDK, and no other slices.
ifeq ($(BR2_PACKAGE_CORE_APPS_CALCULATOR),y)
CORE_APPS_DEPENDENCIES += app-runtime host-app-runtime-macros host-python3 linux-app-runtime

CORE_APPS_GUEST_TARGET = $(if $(BR2_x86_64),linux-x86_64,linux-arm64)

define CORE_APPS_BUILD_CALCULATOR
	rm -rf $(@D)/buildroot-guest
	cd $(@D) && PATH=$(SWIFT_NATIVE_PATH):$(BR_PATH) \
	$(HOST_DIR)/bin/python3 $(APP_RUNTIME_DIR)/Scripts/guest.py bundle \
		--package $(@D) \
		--manifest $(@D)/Manifests/Calculator/App.swift \
		--target $(CORE_APPS_GUEST_TARGET) \
		--dependency AppRuntime=$(APP_RUNTIME_DIR) \
		--plugin-path $(APP_RUNTIME_PLUGIN_DIR) \
		--output $(@D)/buildroot-guest
endef
CORE_APPS_POST_BUILD_HOOKS += CORE_APPS_BUILD_CALCULATOR

# The bundle, and the desktop entry linux-app writes for an app it
# installs, which starts it with the runner.
define CORE_APPS_INSTALL_CALCULATOR
	rm -rf $(TARGET_DIR)/usr/lib/linux-app/org.pureswift.calculator.app
	cp -a $(@D)/buildroot-guest/org.pureswift.calculator.app \
		$(TARGET_DIR)/usr/lib/linux-app/
	rm -f $(TARGET_DIR)/usr/bin/calculator
	$(INSTALL) -D -m 0644 $(CORE_APPS_PKGDIR)/org.pureswift.calculator.desktop \
		$(TARGET_DIR)/usr/share/applications/org.pureswift.calculator.desktop
endef
CORE_APPS_POST_INSTALL_TARGET_HOOKS += CORE_APPS_INSTALL_CALCULATOR
endif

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
	$(if $(BR2_PACKAGE_CORE_APPS_BROWSER),\
		ln -sf ../lib/linux-app/org.pureswift.browser.app/run.sh \
			$(TARGET_DIR)/usr/bin/browser)
	$(if $(BR2_PACKAGE_CORE_APPS_SYSTEM_MONITOR),\
		ln -sf ../lib/linux-app/org.pureswift.systemmonitor.app/run.sh \
			$(TARGET_DIR)/usr/bin/system-monitor)
	$(if $(BR2_PACKAGE_CORE_APPS_SCREENSHOT),\
		ln -sf ../lib/linux-app/org.pureswift.screenshot.app/run.sh \
			$(TARGET_DIR)/usr/bin/screenshot)
endef

$(eval $(swift-cmake-package))
