################################################################################
#
# app-runtime
#
################################################################################

# Upstream has no releases; this is master.
APP_RUNTIME_VERSION = bb02a991df74b757db4b94e31a6ae01636d40f7d
APP_RUNTIME_SITE = $(call github,PureSwift,AppRuntime,$(APP_RUNTIME_VERSION))
APP_RUNTIME_LICENSE = MIT
APP_RUNTIME_LICENSE_FILES = LICENSE
APP_RUNTIME_DEPENDENCIES = \
	host-app-runtime-macros swift-foundation swift-bluetooth swift-coremodel

# The host runtime: the libraries a host links to load an app and answer its
# contracts, each in the Swift resource directory as the system's own are.
# The launcher, bundle-runtime, runs the older bundle format, which
# LinuxAppRuntime's runner has replaced.
APP_RUNTIME_CONF_OPTS = \
	-DAPPRUNTIME_BUILD_HOST=ON \
	-DAPPRUNTIME_BUILD_LAUNCHER=OFF

APP_RUNTIME_C_MODULES = CRuntime CGLES2
APP_RUNTIME_SWIFT_FLAGS = -plugin-path $(APP_RUNTIME_PLUGIN_DIR)

APP_RUNTIME_LIBRARIES = \
	CRuntime RuntimeABI RuntimeCore RuntimeNative DynamicRuntime \
	DynamicObservation DynamicFiles DynamicDefaults DynamicUI DynamicSwiftUI \
	DynamicAudio DynamicBluetooth DynamicCoreModel DynamicDevice \
	DynamicDocuments DynamicFonts DynamicFormatting DynamicGraphics \
	DynamicLocation DynamicMedia DynamicMotion DynamicNFC DynamicNetworking \
	DynamicWebKit RuntimeHost RuntimeAudio RuntimeCoreModel RuntimeDocuments \
	RuntimeFonts RuntimeFormatting RuntimeMedia RuntimeNetworking

$(eval $(swift-cmake-package))
