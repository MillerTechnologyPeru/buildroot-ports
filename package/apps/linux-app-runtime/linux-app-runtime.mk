################################################################################
#
# linux-app-runtime
#
################################################################################

# Upstream has no releases; this is master.
LINUX_APP_RUNTIME_VERSION = cdb4a4d97db06f544e7ddb0ca106e8507b3ffac2
LINUX_APP_RUNTIME_SITE = $(call github,PureSwift,LinuxAppRuntime,$(LINUX_APP_RUNTIME_VERSION))
LINUX_APP_RUNTIME_LICENSE = MIT
LINUX_APP_RUNTIME_LICENSE_FILES = LICENSE
LINUX_APP_RUNTIME_DEPENDENCIES = \
	app-runtime cacao swift-webkit swift-dbus swift-coremodel \
	swift-coremodel-sqlite swift-sqlite swift-freetype swift-harfbuzz \
	swift-fontconfig swift-crypto swift-argument-parser

# Cacao's drawing and the fonts load the Cairo, FreeType and HarfBuzz
# modules, whose headers those libraries install in their own directories.
LINUX_APP_RUNTIME_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/cairo \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2 \
	-Xcc -I$(STAGING_DIR)/usr/include/harfbuzz

# The runner, which runs an app's libapp.so, and linux-app, which installs,
# packages and checks apps. The libraries they're made of are linked in.
LINUX_APP_RUNTIME_EXECUTABLES = linux-app-host linux-app

$(eval $(swift-cmake-package))
