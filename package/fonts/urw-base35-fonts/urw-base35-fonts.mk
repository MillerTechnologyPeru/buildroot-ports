################################################################################
#
# urw-base35-fonts
#
################################################################################

URW_BASE35_FONTS_VERSION = 20200910
URW_BASE35_FONTS_SITE = $(call github,ArtifexSoftware,urw-base35-fonts,$(URW_BASE35_FONTS_VERSION))
URW_BASE35_FONTS_LICENSE = AGPL-3.0 with font exception
URW_BASE35_FONTS_LICENSE_FILES = COPYING LICENSE

# The fontconfig rules carry no order in their names: upstream asks each
# distribution to choose one, and suggests 61, after fontconfig's own
# 60-latin.conf.
define URW_BASE35_FONTS_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/fonts/urw-base35 \
		$(TARGET_DIR)/usr/share/fontconfig/conf.avail \
		$(TARGET_DIR)/etc/fonts/conf.d
	$(INSTALL) -m 0644 -t $(TARGET_DIR)/usr/share/fonts/urw-base35 \
		$(@D)/fonts/*.otf
	cd $(@D)/fontconfig && for conf in *.conf; do \
		$(INSTALL) -m 0644 $${conf} \
			$(TARGET_DIR)/usr/share/fontconfig/conf.avail/61-$${conf} && \
		ln -sf ../../../usr/share/fontconfig/conf.avail/61-$${conf} \
			$(TARGET_DIR)/etc/fonts/conf.d/61-$${conf} || exit 1; \
	done
endef

$(eval $(generic-package))
