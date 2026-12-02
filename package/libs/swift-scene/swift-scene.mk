################################################################################
#
# swift-scene
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_SCENE_VERSION = 65e3904a1cf9c43eec260005134ceb8392e27284
SWIFT_SCENE_SITE = $(call github,PureSwift,swift-scene,$(SWIFT_SCENE_VERSION))
SWIFT_SCENE_LICENSE = MIT, BSD-3-Clause (Quesa-derived parts)
SWIFT_SCENE_LICENSE_FILES = LICENSE LICENSE-Quesa
SWIFT_SCENE_DEPENDENCIES = \
	swift-foundation swift-png swift-jpeg swift-binary-parsing swift-sdl box3d \
	swift-argument-parser

SWIFT_SCENE_LIBRARIES = \
	SceneCore SceneGraph SceneReality SceneFormats SceneUSD SceneUSDKit USDKit \
	SceneModel SceneModelGraph SceneQuickDraw3D ScenePhysics SceneSDL

# ScenePhysics imports CBox3D, which the project installs in the resource
# directory.
SWIFT_SCENE_C_MODULES = CBox3D

SWIFT_SCENE_CONF_OPTS = \
	-DSCENE_BUILD_PHYSICS=ON \
	-DSCENE_BUILD_SDL=ON \
	-DSCENE_BUILD_TOOLS=$(if $(BR2_PACKAGE_SWIFT_SCENE_TOOLS),ON,OFF)

SWIFT_SCENE_EXECUTABLES = \
	$(if $(BR2_PACKAGE_SWIFT_SCENE_TOOLS),scene-convert scene-viewer)

$(eval $(swift-cmake-package))
