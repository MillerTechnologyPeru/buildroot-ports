################################################################################
#
# caladea
#
################################################################################

CALADEA_VERSION = 336a529cfad3d103d6527752686f8331d13e820a
CALADEA_SITE = $(call github,huertatipografica,Caladea,$(CALADEA_VERSION))
CALADEA_LICENSE = OFL-1.1
CALADEA_LICENSE_FILES = OFL.txt

define CALADEA_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fonts/caladea
	$(INSTALL) -m 0644 -t $(TARGET_DIR)/usr/share/fonts/caladea \
		$(@D)/fonts/ttf/*.ttf
endef

$(eval $(generic-package))
