################################################################################
#
# cacao-macros
#
################################################################################

# Cacao's compiler plugin, which implements the @Entry macro. A plugin runs
# inside the compiler, so this is a host package: it is built for the build
# machine, from the same source as the cacao package. Keep the version in
# step with cacao's.
CACAO_MACROS_VERSION = 0074c0c484a577dc76cea725e1a465cc2de757fb
CACAO_MACROS_SITE = $(call github,PureSwift,Cacao,$(CACAO_MACROS_VERSION))
CACAO_MACROS_SOURCE = cacao-$(CACAO_MACROS_VERSION).tar.gz
CACAO_MACROS_DL_SUBDIR = cacao
CACAO_MACROS_LICENSE = MIT
CACAO_MACROS_LICENSE_FILES = LICENSE
HOST_CACAO_MACROS_DEPENDENCIES = host-swift

# The host toolchain's swift-syntax, which it ships for building macros.
HOST_CACAO_MACROS_SWIFT_HOST_DIR = $(SWIFT_NATIVE_PATH)/../lib/swift/host

# One source file over swift-syntax, compiled directly: upstream's CMake
# build of the plugin wants a swift-syntax checkout, which the toolchain's
# copy makes unnecessary.
#
# CACAO_MACROS_LIBRARY leaves out the entry point a plugin executable has;
# the compiler loads the library and finds the macro by name. The run path
# is to the toolchain's swift-syntax libraries.
define HOST_CACAO_MACROS_BUILD_CMDS
	mkdir -p $(@D)/build
	PATH=$(BR_PATH):$(SWIFT_NATIVE_PATH) \
	$(SWIFT_NATIVE_PATH)/swiftc \
		-emit-library -parse-as-library -swift-version 6 -O \
		-D CACAO_MACROS_LIBRARY \
		-module-name CacaoMacros \
		-I $(HOST_CACAO_MACROS_SWIFT_HOST_DIR) \
		-L $(HOST_CACAO_MACROS_SWIFT_HOST_DIR) \
		-lSwiftSyntax -lSwiftSyntaxMacros -lSwiftDiagnostics \
		-Xlinker -rpath -Xlinker $(HOST_CACAO_MACROS_SWIFT_HOST_DIR) \
		-o $(@D)/build/libCacaoMacros.so \
		$(@D)/Sources/CacaoMacros/EntryMacro.swift
endef

# Where every Swift build of the output tree looks for plugins
# (SWIFT_HOST_PLUGIN_DIR, in buildroot-swift's swift package).
define HOST_CACAO_MACROS_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/libCacaoMacros.so \
		$(SWIFT_HOST_PLUGIN_DIR)/libCacaoMacros.so
endef

$(eval $(host-generic-package))
