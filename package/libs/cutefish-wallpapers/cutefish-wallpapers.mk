################################################################################
#
# cutefish-wallpapers
#
################################################################################

# 2026-11-13
CUTEFISH_WALLPAPERS_VERSION = d0e37fb7e9a6498b0d5f31c51a7df3facbae15c9
CUTEFISH_WALLPAPERS_SITE = $(call github,cutefishos,wallpapers,$(CUTEFISH_WALLPAPERS_VERSION))
CUTEFISH_WALLPAPERS_LICENSE = Unsplash License
CUTEFISH_WALLPAPERS_LICENSE_FILES = LICENSE

# Copied rather than built with its CMake, which installs account pictures for
# CutefishOS's login screen too.
define CUTEFISH_WALLPAPERS_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/share/backgrounds/cutefishos
	$(INSTALL) -m 0644 $(@D)/sources/*.jpg \
		$(TARGET_DIR)/usr/share/backgrounds/cutefishos
endef

$(eval $(generic-package))
