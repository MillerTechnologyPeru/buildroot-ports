################################################################################
#
# perry-swift-runtime
#
################################################################################

# Perry's commit: the overlays are built from its Darwin/ sources, and must
# match the providers perry builds. Read from perry.mk, which is included
# after this file.
PERRY_SWIFT_RUNTIME_VERSION = $(shell sed -n 's/^PERRY_VERSION = //p' \
	$(BR2_EXTERNAL_SWIFTLINUXPORTS_PATH)/package/tools/perry/perry.mk)

# Built on a Mac by swift-linux's build-perry-darwin workflow, one asset for
# each architecture and Perry commit.
PERRY_SWIFT_RUNTIME_ARCH = $(if $(BR2_aarch64),arm64,x86_64)
PERRY_SWIFT_RUNTIME_SOURCE = \
	perry-swift-runtime-$(PERRY_SWIFT_RUNTIME_ARCH)-$(shell echo $(PERRY_SWIFT_RUNTIME_VERSION) | cut -c1-12).tar.gz
PERRY_SWIFT_RUNTIME_SITE = \
	https://github.com/MillerTechnologyPeru/swift-linux/releases/download/perry-darwin-latest
PERRY_SWIFT_RUNTIME_LICENSE = Apache-2.0 with Runtime Library Exception (Swift), MIT (Perry)

# No .hash file: the build is not reproducible, so a Perry bump cannot know
# its hash. The workflow publishes one beside the asset, which is checked
# instead.
PERRY_SWIFT_RUNTIME_EXTRA_DOWNLOADS = $(PERRY_SWIFT_RUNTIME_SOURCE).sha256

define PERRY_SWIFT_RUNTIME_CHECK_SHA256
	cd $(PERRY_SWIFT_RUNTIME_DL_DIR) && \
		sha256sum -c $(PERRY_SWIFT_RUNTIME_SOURCE).sha256
endef
PERRY_SWIFT_RUNTIME_PRE_EXTRACT_HOOKS += PERRY_SWIFT_RUNTIME_CHECK_SHA256

# Mach-O libraries for perry to load, not for the target's linker.
define PERRY_SWIFT_RUNTIME_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/lib/perry/swift-runtime
	mkdir -p $(TARGET_DIR)/usr/lib/perry/swift-runtime
	cp -a $(@D)/. $(TARGET_DIR)/usr/lib/perry/swift-runtime/
	rm -f $(TARGET_DIR)/usr/lib/perry/swift-runtime/.stamp_* \
		$(TARGET_DIR)/usr/lib/perry/swift-runtime/.files-list* \
		$(TARGET_DIR)/usr/lib/perry/swift-runtime/.applied_patches_list
endef

$(eval $(generic-package))
