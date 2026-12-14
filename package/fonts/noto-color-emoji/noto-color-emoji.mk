################################################################################
#
# noto-color-emoji
#
################################################################################

# The font is built in the repository and committed there; the archive of
# the whole repository is several hundred megabytes of drawings, so the
# font and its licence are fetched on their own.
NOTO_COLOR_EMOJI_VERSION = 99701e07d3d1fe1bdbcdb14964547f0fd592966f
NOTO_COLOR_EMOJI_REPO = https://raw.githubusercontent.com/googlefonts/noto-emoji/$(NOTO_COLOR_EMOJI_VERSION)
NOTO_COLOR_EMOJI_SITE = $(NOTO_COLOR_EMOJI_REPO)/2D/fonts
NOTO_COLOR_EMOJI_SOURCE = NotoColorEmoji.ttf
NOTO_COLOR_EMOJI_EXTRA_DOWNLOADS = $(NOTO_COLOR_EMOJI_REPO)/LICENSE
NOTO_COLOR_EMOJI_LICENSE = OFL-1.1
NOTO_COLOR_EMOJI_LICENSE_FILES = LICENSE

define NOTO_COLOR_EMOJI_EXTRACT_CMDS
	cp $(NOTO_COLOR_EMOJI_DL_DIR)/NotoColorEmoji.ttf $(@D)/
	cp $(NOTO_COLOR_EMOJI_DL_DIR)/LICENSE $(@D)/
endef

define NOTO_COLOR_EMOJI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/NotoColorEmoji.ttf \
		$(TARGET_DIR)/usr/share/fonts/noto/NotoColorEmoji.ttf
endef

$(eval $(generic-package))
