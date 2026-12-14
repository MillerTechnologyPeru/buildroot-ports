################################################################################
#
# cascadia-code
#
################################################################################

# Microsoft's release archive is 150 MB of every format; the variable fonts
# are Google Fonts' copies, fetched file by file from the google/fonts
# repository. Their names have brackets, written %5B and %5D in the URLs,
# and they are installed without them.
CASCADIA_CODE_VERSION = 97b86ff6f36da243cc5de16185f9e82eebec2970
CASCADIA_CODE_FONTS = https://raw.githubusercontent.com/google/fonts/$(CASCADIA_CODE_VERSION)/ofl
CASCADIA_CODE_SITE = $(CASCADIA_CODE_FONTS)/cascadiacode
CASCADIA_CODE_SOURCE = OFL.txt
CASCADIA_CODE_EXTRA_DOWNLOADS = \
	$(CASCADIA_CODE_FONTS)/cascadiacode/CascadiaCode%5Bwght%5D.ttf \
	$(CASCADIA_CODE_FONTS)/cascadiacode/CascadiaCode-Italic%5Bwght%5D.ttf \
	$(CASCADIA_CODE_FONTS)/cascadiamono/CascadiaMono%5Bwght%5D.ttf \
	$(CASCADIA_CODE_FONTS)/cascadiamono/CascadiaMono-Italic%5Bwght%5D.ttf
CASCADIA_CODE_LICENSE = OFL-1.1
CASCADIA_CODE_LICENSE_FILES = OFL.txt

define CASCADIA_CODE_EXTRACT_CMDS
	cp $(CASCADIA_CODE_DL_DIR)/OFL.txt $(@D)/
	for font in CascadiaCode CascadiaCode-Italic CascadiaMono CascadiaMono-Italic; do \
		cp "$(CASCADIA_CODE_DL_DIR)/$${font}%5Bwght%5D.ttf" $(@D)/$${font}.ttf || exit 1; \
	done
endef

define CASCADIA_CODE_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fonts/cascadia
	$(INSTALL) -m 0644 -t $(TARGET_DIR)/usr/share/fonts/cascadia $(@D)/*.ttf
endef

$(eval $(generic-package))
