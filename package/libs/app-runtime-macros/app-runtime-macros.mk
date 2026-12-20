################################################################################
#
# app-runtime-macros
#
################################################################################

# The compiler plugins for AppRuntime's macros (#DynamicRuntime and
# #DynamicCallback, @Observable and its companions), from app-runtime's
# source. A plugin runs in the compiler, so it's built for the build machine,
# against the host Swift toolchain's own swift-syntax, and installed in a
# directory of their own: ObservationMacros shares its name with the
# toolchain's, and in the directory every Swift build looks in it replaces
# that one for all of them.
APP_RUNTIME_MACROS_VERSION = bb02a991df74b757db4b94e31a6ae01636d40f7d
APP_RUNTIME_MACROS_SITE = $(call github,PureSwift,AppRuntime,$(APP_RUNTIME_MACROS_VERSION))
APP_RUNTIME_MACROS_SOURCE = app-runtime-$(APP_RUNTIME_MACROS_VERSION).tar.gz
APP_RUNTIME_MACROS_DL_SUBDIR = app-runtime
APP_RUNTIME_MACROS_LICENSE = MIT
APP_RUNTIME_MACROS_LICENSE_FILES = LICENSE

# Given to -plugin-path by the builds that use AppRuntime.
APP_RUNTIME_PLUGIN_DIR = $(SWIFT_HOST_PLUGIN_DIR)/app-runtime

HOST_APP_RUNTIME_MACROS_DEPENDENCIES = host-swift host-cmake host-ninja

define HOST_APP_RUNTIME_MACROS_CONFIGURE_CMDS
	rm -rf $(@D)/buildroot-build
	PATH=$(BR_PATH):$(SWIFT_NATIVE_PATH) \
	$(BR2_CMAKE) -S $(@D) -B $(@D)/buildroot-build -G Ninja \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX=$(HOST_DIR) \
		-DCMAKE_Swift_COMPILER=$(SWIFT_NATIVE_PATH)/swiftc \
		-DCMAKE_C_COMPILER=$(SWIFT_NATIVE_PATH)/clang \
		-DAPPRUNTIME_BUILD_MACROS=ON \
		-DAPPRUNTIME_BUILD_LAUNCHER=OFF
endef

# Only the plugins: the project's AppRuntime library isn't for the host.
define HOST_APP_RUNTIME_MACROS_BUILD_CMDS
	PATH=$(BR_PATH):$(SWIFT_NATIVE_PATH) \
	$(BR2_CMAKE) --build $(@D)/buildroot-build -j $(PARALLEL_JOBS) \
		--target DynamicRuntimeMacros ObservationMacros
endef

define HOST_APP_RUNTIME_MACROS_INSTALL_CMDS
	$(foreach plugin,DynamicRuntimeMacros ObservationMacros,\
		$(INSTALL) -D -m 0755 $(@D)/buildroot-build/lib$(plugin).so \
			$(APP_RUNTIME_PLUGIN_DIR)/lib$(plugin).so$(sep))
	rm -f $(SWIFT_HOST_PLUGIN_DIR)/libDynamicRuntimeMacros.so \
		$(SWIFT_HOST_PLUGIN_DIR)/libObservationMacros.so
endef

$(eval $(host-generic-package))
