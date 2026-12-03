################################################################################
#
# swift-javascriptcore
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_JAVASCRIPTCORE_VERSION = e36b00b5c8b277d5d8d7b93defe34111662b441e
SWIFT_JAVASCRIPTCORE_SITE = $(call github,PureSwift,JavaScriptCore,$(SWIFT_JAVASCRIPTCORE_VERSION))
SWIFT_JAVASCRIPTCORE_LICENSE = MIT
SWIFT_JAVASCRIPTCORE_LICENSE_FILES = LICENSE
SWIFT_JAVASCRIPTCORE_DEPENDENCIES = swift-foundation wpewebkit

SWIFT_JAVASCRIPTCORE_LIBRARIES = JavaScriptCoreSwift
SWIFT_JAVASCRIPTCORE_C_MODULES = CJavaScriptCore

# The engine is WPE WebKit's JavaScriptCore, whose headers sit under
# wpe-webkit-2.0 as <JavaScriptCore/JavaScript.h>.
SWIFT_JAVASCRIPTCORE_CONF_OPTS = -DJAVASCRIPTCORE_PKG_CONFIG=wpe-webkit-2.0
SWIFT_JAVASCRIPTCORE_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/wpe-webkit-2.0

$(eval $(swift-cmake-package))
