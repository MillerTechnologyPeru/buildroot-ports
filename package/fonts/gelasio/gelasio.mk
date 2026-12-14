################################################################################
#
# gelasio
#
################################################################################

GELASIO_VERSION = 7ab20e7e5c42791e603b9ee3201a0b49849cfdb2
GELASIO_SITE = $(call github,googlefonts,gelasio,$(GELASIO_VERSION))
GELASIO_LICENSE = OFL-1.1
GELASIO_LICENSE_FILES = OFL.txt

define GELASIO_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fonts/gelasio
	$(INSTALL) -m 0644 -t $(TARGET_DIR)/usr/share/fonts/gelasio \
		$(@D)/fonts/ttf/*.ttf
endef

$(eval $(generic-package))
