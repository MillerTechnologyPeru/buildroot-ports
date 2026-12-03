################################################################################
#
# es-theme-dii-ess-aye
#
################################################################################

ES_THEME_DII_ESS_AYE_VERSION = 5c03a5a08cca01cfcb08edb08467e48dfeb8c0bb
ES_THEME_DII_ESS_AYE_SITE = $(call github,colemancda,dii-ess-aye,$(ES_THEME_DII_ESS_AYE_VERSION))
ES_THEME_DII_ESS_AYE_LICENSE = MIT
ES_THEME_DII_ESS_AYE_LICENSE_FILES = LICENSE

ES_THEME_DII_ESS_AYE_THEME_DIR = /usr/share/emulationstation/themes/dii-ess-aye

# The theme files only: its scripts set the theme up on upstream's system,
# which the RG DS's EmulationStation session does here, and the previews
# are the README's.
define ES_THEME_DII_ESS_AYE_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)$(ES_THEME_DII_ESS_AYE_THEME_DIR)
	$(INSTALL) -d $(TARGET_DIR)$(ES_THEME_DII_ESS_AYE_THEME_DIR)
	cp -a $(@D)/assets $(@D)/theme.xml $(@D)/theme-rgds.xml $(@D)/theme-thor.xml \
		$(@D)/LICENSE $(TARGET_DIR)$(ES_THEME_DII_ESS_AYE_THEME_DIR)/
	$(INSTALL) -d $(TARGET_DIR)/etc/emulationstation
	ln -sfn ../../usr/share/emulationstation/themes \
		$(TARGET_DIR)/etc/emulationstation/themes
endef

$(eval $(generic-package))
