################################################################################
#
# cacao
#
################################################################################

# Upstream has no releases of the SwiftUI implementation; this is develop.
CACAO_VERSION = da069f6c93e4e22e06bdd2154ef92ac63e1901d3
CACAO_SITE = $(call github,PureSwift,Cacao,$(CACAO_VERSION))
CACAO_LICENSE = MIT
CACAO_LICENSE_FILES = LICENSE
# host-cacao-macros is not needed to build Cacao; it is here so that whatever
# builds against Cacao can use the @Entry macro.
CACAO_DEPENDENCIES = \
	host-cacao-macros swift-foundation silica swift-sdl swift-dbus sdl3 wayland

# The demo's command line.
ifeq ($(BR2_PACKAGE_CACAO_DEMO),y)
CACAO_DEPENDENCIES += swift-argument-parser
endif

# CacaoWayland's C module, which Cacao installs in the resource directory.
CACAO_C_MODULES = CacaoWayland

CACAO_LIBRARIES = \
	Cacao CacaoCompositor CacaoDBus CacaoDBusMenu CacaoHost CacaoIconTheme CacaoRender \
	CacaoSDL CacaoSDLRenderer CacaoScrollPhysics CacaoTokens CacaoWayland \
	Combine SwiftUI

# Loading Silica's Cairo backend loads the Cairo module and its C modules,
# whose headers cairo and FreeType install in their own directories.
CACAO_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/cairo \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2

# Without library evolution, like the Silica, SDL and DBus modules it is
# built on: the image's Swift libraries are built together, by one compiler.
CACAO_CONF_OPTS = \
	-DSDL3_DIR=$(STAGING_DIR)/usr/lib/cmake/SDL3 \
	-DCACAO_ENABLE_LIBRARY_EVOLUTION=OFF \
	-DCACAO_BUILD_HOST=ON \
	-DCACAO_BUILD_SWIFTUI=ON \
	-DCACAO_BUILD_MACROS=OFF \
	-DCACAO_BUILD_DEMO=$(if $(BR2_PACKAGE_CACAO_DEMO),ON,OFF)

CACAO_EXECUTABLES = $(if $(BR2_PACKAGE_CACAO_DEMO),CacaoDemo)

$(eval $(swift-cmake-package))
