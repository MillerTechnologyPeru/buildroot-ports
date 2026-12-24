################################################################################
#
# swift-scene
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_SCENE_VERSION = 1e98d6c33071e6ef8220d7b7f5c9031d0b480d7c
SWIFT_SCENE_SITE = $(call github,PureSwift,swift-scene,$(SWIFT_SCENE_VERSION))
SWIFT_SCENE_LICENSE = MIT, BSD-3-Clause (Quesa-derived parts)
SWIFT_SCENE_LICENSE_FILES = LICENSE LICENSE-Quesa
SWIFT_SCENE_DEPENDENCIES = \
	swift-foundation swift-png swift-jpeg swift-binary-parsing swift-sdl swift-math \
	swift-argument-parser swift-freetype swift-fontconfig

SWIFT_SCENE_LIBRARIES = \
	SceneCore SceneGraph SceneArchive SceneReality SceneFormats SceneUSD \
	SceneUSDKit USDKit SceneModel SceneModelGraph SceneQuickDraw3D SceneSCN \
	SceneKit Physics3D ScenePhysics SceneSCNPhysics SceneGL SceneSDL \
	SceneRealityPhysics SceneRealityText RealityKit

# RealityKit's generated text (SceneRealityText) imports FreeTypeSwift, whose
# C module includes FreeType's headers from their own directory. Where Cacao
# is already built, its Silica modules are found too, and they include
# Cairo's headers the same way.
SWIFT_SCENE_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/cairo \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2

SWIFT_SCENE_CONF_OPTS = \
	-DSCENE_BUILD_PHYSICS=ON \
	-DSCENE_BUILD_SDL=ON \
	-DSCENE_BUILD_TEXT=ON \
	-DSCENE_BUILD_TOOLS=$(if $(BR2_PACKAGE_SWIFT_SCENE_TOOLS),ON,OFF) \
	-DSCENE_BUILD_QUICKDRAW3D=$(if $(BR2_PACKAGE_SWIFT_SCENE_QUICKDRAW3D),ON,OFF)

# libQuickDraw3D: QuickDraw 3D 1.6's C API, which the project installs in
# /usr/lib, with its headers in /usr/include/QuickDraw3D.
ifeq ($(BR2_PACKAGE_SWIFT_SCENE_QUICKDRAW3D),y)
define SWIFT_SCENE_INSTALL_QUICKDRAW3D
	cp -a $(STAGING_DIR)/usr/lib/libQuickDraw3D.so* $(TARGET_DIR)/usr/lib/
endef
SWIFT_SCENE_POST_INSTALL_TARGET_HOOKS += SWIFT_SCENE_INSTALL_QUICKDRAW3D
endif

SWIFT_SCENE_EXECUTABLES = \
	$(if $(BR2_PACKAGE_SWIFT_SCENE_TOOLS),scene-convert scene-viewer)

$(eval $(swift-cmake-package))
