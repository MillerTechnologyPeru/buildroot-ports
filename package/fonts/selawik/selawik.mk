################################################################################
#
# selawik
#
################################################################################

SELAWIK_VERSION = 1.01
SELAWIK_SOURCE = Selawik_Release.zip
SELAWIK_SITE = https://github.com/microsoft/Selawik/releases/download/$(SELAWIK_VERSION)
# The release has the fonts only; the licence is the repository's.
SELAWIK_EXTRA_DOWNLOADS = \
	https://raw.githubusercontent.com/microsoft/Selawik/89362e84731d1f5777fa078fd4d5ebbd339e4378/LICENSE.txt
SELAWIK_LICENSE = OFL-1.1
SELAWIK_LICENSE_FILES = LICENSE.txt

define SELAWIK_EXTRACT_CMDS
	$(UNZIP) -d $(@D) $(SELAWIK_DL_DIR)/$(SELAWIK_SOURCE) '*.ttf'
	cp $(SELAWIK_DL_DIR)/LICENSE.txt $(@D)/
endef

# Segoe UI's name as well as Selawik's, so apps that ask for it by name
# get it.
define SELAWIK_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fonts/selawik
	$(INSTALL) -m 0644 -t $(TARGET_DIR)/usr/share/fonts/selawik $(@D)/*.ttf
	$(INSTALL) -D -m 0644 $(SELAWIK_PKGDIR)/30-selawik.conf \
		$(TARGET_DIR)/etc/fonts/conf.d/30-selawik.conf
endef

$(eval $(generic-package))
