################################################################################
#
# metal2vulkan
#
################################################################################

# The perry-capi branch of MillerTechnologyPeru's fork, which adds the C ABI
# crate (capi/) Perry's Metal provider uses, and its lock file.
METAL2VULKAN_VERSION = e998997519d5d13f92a3740f0c036154b82d04d9
METAL2VULKAN_SITE = $(call github,MillerTechnologyPeru,metal2vulkan,$(METAL2VULKAN_VERSION))
# GPL-2.0-or-later OR LGPL-3.0-or-later: a separate library that programs
# open at run time, so the LGPL's terms are the ones that matter here.
METAL2VULKAN_LICENSE = GPL-2.0+ or LGPL-3.0+
METAL2VULKAN_LICENSE_FILES = LICENSE LICENSE-GPL-2.0 LICENSE-LGPL-3.0
METAL2VULKAN_DEPENDENCIES = vulkan-loader

# The C ABI crate, a workspace of its own over the runtime crates.
METAL2VULKAN_SUBDIR = capi

METAL2VULKAN_LIB_DIR = \
	$(@D)/capi/target/$(RUSTC_TARGET_NAME)/$(if $(BR2_ENABLE_DEBUG),debug,release)

# libmetal2vulkan.so, the name Perry's Metal provider opens.
define METAL2VULKAN_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(METAL2VULKAN_LIB_DIR)/libmetal2vulkan_capi.so \
		$(TARGET_DIR)/usr/lib/libmetal2vulkan.so
endef

$(eval $(cargo-package))
