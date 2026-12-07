################################################################################
#
# swift-scene
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_SCENE_VERSION = 20c243503cdc8dbd1029326c0531d7f608f31e3e
SWIFT_SCENE_SITE = $(call github,PureSwift,swift-scene,$(SWIFT_SCENE_VERSION))
SWIFT_SCENE_LICENSE = MIT, BSD-3-Clause (Quesa-derived parts)
SWIFT_SCENE_LICENSE_FILES = LICENSE LICENSE-Quesa
SWIFT_SCENE_DEPENDENCIES = \
	swift-foundation swift-png swift-jpeg swift-binary-parsing swift-sdl box3d \
	swift-argument-parser swift-freetype swift-fontconfig

SWIFT_SCENE_LIBRARIES = \
	SceneCore SceneGraph SceneReality SceneFormats SceneUSD SceneUSDKit USDKit \
	SceneModel SceneModelGraph SceneQuickDraw3D SceneSCN SceneKit ScenePhysics \
	SceneSCNPhysics SceneSDL SceneRealityPhysics SceneRealityText RealityKit

# RealityKit's generated text (SceneRealityText) imports FreeTypeSwift, whose
# C module includes FreeType's headers from their own directory.
SWIFT_SCENE_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2

# ScenePhysics imports CBox3D, which the project installs in the resource
# directory.
SWIFT_SCENE_C_MODULES = CBox3D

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
