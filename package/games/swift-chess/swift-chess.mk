################################################################################
#
# swift-chess
#
################################################################################

# Upstream has no releases; this is its linux branch.
SWIFT_CHESS_VERSION = 0c36768c8c0c333029bc1bd7309bc1330a413a90
SWIFT_CHESS_SITE = $(call github,colemancda,swift-chess,$(SWIFT_CHESS_VERSION))
# sjeng is built into the app bundle, under the GPL.
SWIFT_CHESS_LICENSE = MIT, GPL-2.0+ (sjeng, its settings and opening book)
SWIFT_CHESS_LICENSE_FILES = LICENSE LICENSES/GPL-2.0.txt
SWIFT_CHESS_DEPENDENCIES = swift-foundation swift-subprocess swift-system

# sjeng is a submodule, External/sjeng, which GitHub's archives leave out:
# its own archive, at the commit the submodule points to, is unpacked there.
SWIFT_CHESS_SJENG_VERSION = 9a5c35ab0ceeaf4991180dfeeb07f19f81548e98
SWIFT_CHESS_EXTRA_DOWNLOADS = \
	https://github.com/Swift-System-Packages/sjeng/archive/$(SWIFT_CHESS_SJENG_VERSION)/sjeng-$(SWIFT_CHESS_SJENG_VERSION).tar.gz

define SWIFT_CHESS_EXTRACT_SJENG
	mkdir -p $(@D)/External/sjeng
	$(call suitable-extractor,sjeng-$(SWIFT_CHESS_SJENG_VERSION).tar.gz) \
		$(SWIFT_CHESS_DL_DIR)/sjeng-$(SWIFT_CHESS_SJENG_VERSION).tar.gz | \
		$(TAR) --strip-components=1 -C $(@D)/External/sjeng $(TAR_OPTIONS) -
endef
SWIFT_CHESS_POST_EXTRACT_HOOKS += SWIFT_CHESS_EXTRACT_SJENG

# Everything installs as one app bundle, com.colemancda.chess.app: the
# libraries, engine-match, sjeng and sjeng's files, with engine-match on the
# path through the bundle's run.sh.
define SWIFT_CHESS_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/usr/lib/linux-app $(TARGET_DIR)/usr/bin
	cp -a $(STAGING_DIR)/usr/lib/linux-app/com.colemancda.chess.app \
		$(TARGET_DIR)/usr/lib/linux-app/
	ln -sf ../lib/linux-app/com.colemancda.chess.app/run.sh \
		$(TARGET_DIR)/usr/bin/engine-match
endef

$(eval $(swift-cmake-package))
