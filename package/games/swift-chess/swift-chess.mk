################################################################################
#
# swift-chess
#
################################################################################

# Upstream has no releases; this is main.
SWIFT_CHESS_VERSION = d6caf85e90ab8540a09b88dadb14df013e7e4d8b
SWIFT_CHESS_SITE = $(call github,colemancda,swift-chess,$(SWIFT_CHESS_VERSION))
# sjeng's settings and opening book are sjeng's, under the GPL.
SWIFT_CHESS_LICENSE = MIT, GPL-2.0+ (sjeng's settings and opening book)
SWIFT_CHESS_LICENSE_FILES = LICENSE LICENSES/GPL-2.0.txt
SWIFT_CHESS_DEPENDENCIES = swift-foundation swift-subprocess swift-system

SWIFT_CHESS_LIBRARIES = ChessCore ChessEngine ChessSearch ChessGame
SWIFT_CHESS_EXECUTABLES = engine-match

define SWIFT_CHESS_INSTALL_SJENG_FILES
	$(foreach file,sjeng.rc normal.opn,\
		$(INSTALL) -D -m 0644 $(STAGING_DIR)/usr/share/swift-chess/sjeng/$(file) \
			$(TARGET_DIR)/usr/share/swift-chess/sjeng/$(file)$(sep))
endef
SWIFT_CHESS_POST_INSTALL_TARGET_HOOKS += SWIFT_CHESS_INSTALL_SJENG_FILES

$(eval $(swift-cmake-package))
