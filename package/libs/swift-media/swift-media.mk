################################################################################
#
# swift-media
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_MEDIA_VERSION = 33b5371bac2a8077dcbfe80b78a2600bb5f7bd71
SWIFT_MEDIA_SITE = $(call github,PureSwift,Media,$(SWIFT_MEDIA_VERSION))
SWIFT_MEDIA_LICENSE = MIT
SWIFT_MEDIA_LICENSE_FILES = LICENSE
SWIFT_MEDIA_DEPENDENCIES = host-pkgconf swift-foundation swift-sdl ffmpeg

SWIFT_MEDIA_LIBRARIES = \
	MediaCore PixelBuffers VideoCodec AudioCodec MediaFiles MediaPlayback \
	MediaSDL

# Its Swift modules are built without library evolution, so whatever imports
# them imports their FFmpeg modules as well; the project installs them in the
# resource directory.
SWIFT_MEDIA_C_MODULES = CFFmpeg CFFmpegScale CFFmpegResample CFFmpegFormat CFFmpegFilter

# Apple's media frameworks, over Cacao. Loading Cacao's modules loads
# Silica's Cairo modules, whose headers cairo and FreeType install in their
# own directories.
ifeq ($(BR2_PACKAGE_SWIFT_MEDIA_AVFOUNDATION),y)
SWIFT_MEDIA_DEPENDENCIES += cacao
SWIFT_MEDIA_LIBRARIES += CoreAudioTypes CoreVideo CoreMedia VideoToolbox AudioToolbox AVFoundation AVKit
SWIFT_MEDIA_CONF_OPTS = -DMEDIA_BUILD_AVFOUNDATION=ON
SWIFT_MEDIA_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/cairo \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2
else
SWIFT_MEDIA_CONF_OPTS = -DMEDIA_BUILD_AVFOUNDATION=OFF
endif

$(eval $(swift-cmake-package))
