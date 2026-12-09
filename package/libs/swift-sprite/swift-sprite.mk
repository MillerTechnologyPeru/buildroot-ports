################################################################################
#
# swift-sprite
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_SPRITE_VERSION = 94e784e3c519873b53d32fda6598b7592295a001
SWIFT_SPRITE_SITE = $(call github,PureSwift,swift-sprite,$(SWIFT_SPRITE_VERSION))
SWIFT_SPRITE_LICENSE = MIT
SWIFT_SPRITE_LICENSE_FILES = LICENSE
SWIFT_SPRITE_DEPENDENCIES = \
	host-pkgconf swift-foundation swift-png swift-freetype swift-harfbuzz \
	swift-sdl sdl3_mixer box2d

SWIFT_SPRITE_LIBRARIES = \
	SpriteMath SpriteCore SpritePhysics SpriteGraph SpriteFormats SpriteText SpriteSDL \
	SpriteAudio

# Loading the FreeTypeSwift and HarfBuzzSwift modules loads their C modules,
# whose headers FreeType and HarfBuzz install in their own directories.
SWIFT_SPRITE_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2 \
	-Xcc -I$(STAGING_DIR)/usr/include/harfbuzz

# SpritePhysics imports CBox2D, which the project installs in the resource
# directory.
SWIFT_SPRITE_C_MODULES = CBox2D

# Video, over FFmpeg, and the viewer, which shows it.
ifeq ($(BR2_PACKAGE_SWIFT_SPRITE_VIEWER),y)
SWIFT_SPRITE_DEPENDENCIES += ffmpeg swift-argument-parser
SWIFT_SPRITE_LIBRARIES += SpriteVideo
SWIFT_SPRITE_C_MODULES += CSpriteFFmpeg
SWIFT_SPRITE_EXECUTABLES = sprite-viewer
SWIFT_SPRITE_CONF_OPTS = -DSPRITE_BUILD_VIDEO=ON -DSPRITE_BUILD_VIEWER=ON
else
SWIFT_SPRITE_CONF_OPTS = -DSPRITE_BUILD_VIDEO=OFF -DSPRITE_BUILD_VIEWER=OFF
endif

$(eval $(swift-cmake-package))
