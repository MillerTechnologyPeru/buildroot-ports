################################################################################
#
# carlito
#
################################################################################

# Carlito's repository holds its sources only; the fonts are Google Fonts'
# build, fetched file by file from the google/fonts repository.
CARLITO_VERSION = 97b86ff6f36da243cc5de16185f9e82eebec2970
CARLITO_SITE = https://raw.githubusercontent.com/google/fonts/$(CARLITO_VERSION)/ofl/carlito
CARLITO_SOURCE = Carlito-Regular.ttf
CARLITO_FILES = Carlito-Bold.ttf Carlito-Italic.ttf Carlito-BoldItalic.ttf OFL.txt
CARLITO_EXTRA_DOWNLOADS = $(addprefix $(CARLITO_SITE)/,$(CARLITO_FILES))
CARLITO_LICENSE = OFL-1.1
CARLITO_LICENSE_FILES = OFL.txt

define CARLITO_EXTRACT_CMDS
	cp $(addprefix $(CARLITO_DL_DIR)/,$(CARLITO_SOURCE) $(CARLITO_FILES)) $(@D)/
endef

define CARLITO_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fonts/carlito
	$(INSTALL) -m 0644 -t $(TARGET_DIR)/usr/share/fonts/carlito $(@D)/*.ttf
endef

$(eval $(generic-package))
