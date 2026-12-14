################################################################################
#
# inter
#
################################################################################

INTER_VERSION = 4.1
INTER_SOURCE = Inter-$(INTER_VERSION).zip
INTER_SITE = https://github.com/rsms/inter/releases/download/v$(INTER_VERSION)
INTER_LICENSE = OFL-1.1
INTER_LICENSE_FILES = LICENSE.txt

define INTER_EXTRACT_CMDS
	$(UNZIP) -d $(@D) $(INTER_DL_DIR)/$(INTER_SOURCE) \
		LICENSE.txt 'extras/ttf/Inter-*.ttf'
endef

define INTER_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fonts/inter
	$(INSTALL) -m 0644 -t $(TARGET_DIR)/usr/share/fonts/inter \
		$(@D)/extras/ttf/Inter-*.ttf
endef

$(eval $(generic-package))
