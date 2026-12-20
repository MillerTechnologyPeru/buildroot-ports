################################################################################
#
# tunki-platform
#
################################################################################

# Upstream has no releases; this is main.
TUNKI_PLATFORM_VERSION = 92b9ae1c95f0b1ef529348a7ed28f61db42058f2
TUNKI_PLATFORM_SITE = $(call github,TunkiOS,Platform,$(TUNKI_PLATFORM_VERSION))
TUNKI_PLATFORM_LICENSE = MIT
TUNKI_PLATFORM_LICENSE_FILES = LICENSE
TUNKI_PLATFORM_DEPENDENCIES = host-pkgconf sdl3 swift-foundation swift-bluetooth
TUNKI_PLATFORM_INSTALL_STAGING = YES

# The Linux platform library is a SwiftPM build that downloads its packages,
# so the POSIX one is what installs as libTunkiPlatform.so.
TUNKI_PLATFORM_CONF_OPTS = \
	-DTKP_PLATFORM=POSIX \
	-DTKP_BUILD_SDL=ON \
	-DTKP_BUILD_SWIFT=ON \
	-DTKP_BUILD_TESTS=OFF \
	-DBluetooth_LIBRARY=$(STAGING_DIR)/usr/lib/swift/$(SWIFT_LIB_SUBDIR)/libBluetooth.so \
	-DBluetooth_MODULE_DIR=$(STAGING_DIR)/usr/lib/swift/$(SWIFT_LIB_SUBDIR)/$(SWIFT_TARGET_ARCH)

# The project has no install rule for its Swift module.
define TUNKI_PLATFORM_INSTALL_SWIFT_MODULE
	mkdir -p $(STAGING_DIR)/usr/lib/swift/$(SWIFT_LIB_SUBDIR)/$(SWIFT_TARGET_ARCH)
	find $(TUNKI_PLATFORM_BUILDDIR) -name 'libTunkiPlatformSwift.a' \
		-exec cp -f {} $(STAGING_DIR)/usr/lib/swift/$(SWIFT_LIB_SUBDIR)/ \;
	rm -rf $(STAGING_DIR)/usr/lib/swift/$(SWIFT_LIB_SUBDIR)/$(SWIFT_TARGET_ARCH)/TunkiPlatform.swift{module,doc}
	cp -r $(TUNKI_PLATFORM_BUILDDIR)/TunkiPlatform.swift{module,doc} \
		$(STAGING_DIR)/usr/lib/swift/$(SWIFT_LIB_SUBDIR)/$(SWIFT_TARGET_ARCH)/
endef
TUNKI_PLATFORM_POST_INSTALL_STAGING_HOOKS += TUNKI_PLATFORM_INSTALL_SWIFT_MODULE

define TUNKI_PLATFORM_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/lib
	cp -a $(STAGING_DIR)/usr/lib/libTunkiPlatform*.so* $(TARGET_DIR)/usr/lib/
endef

$(eval $(swift-cmake-package))
