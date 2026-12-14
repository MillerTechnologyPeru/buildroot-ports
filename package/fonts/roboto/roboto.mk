################################################################################
#
# roboto
#
################################################################################

ROBOTO_VERSION = 3.016
ROBOTO_SOURCE = Roboto_v$(ROBOTO_VERSION).zip
ROBOTO_SITE = https://github.com/googlefonts/roboto-3-classic/releases/download/v$(ROBOTO_VERSION)
# The release has the fonts only; the licence is the repository's.
ROBOTO_EXTRA_DOWNLOADS = \
	https://raw.githubusercontent.com/googlefonts/roboto-3-classic/5166f3d07889bf7d3732fb72e09623d7e52f862b/OFL.txt
ROBOTO_LICENSE = OFL-1.1
ROBOTO_LICENSE_FILES = OFL.txt

define ROBOTO_EXTRACT_CMDS
	$(UNZIP) -d $(@D) $(ROBOTO_DL_DIR)/$(ROBOTO_SOURCE) 'android/static/Roboto-*.ttf'
	cp $(ROBOTO_DL_DIR)/OFL.txt $(@D)/
endef

define ROBOTO_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fonts/roboto
	$(INSTALL) -m 0644 -t $(TARGET_DIR)/usr/share/fonts/roboto \
		$(@D)/android/static/Roboto-*.ttf
endef

$(eval $(generic-package))
