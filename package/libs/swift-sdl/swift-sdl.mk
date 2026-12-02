################################################################################
#
# swift-sdl
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_SDL_VERSION = b9dba266196e51fbbc1d7adabf541f465b18cd4c
SWIFT_SDL_SITE = $(call github,PureSwift,SDL,$(SWIFT_SDL_VERSION))
SWIFT_SDL_LICENSE = MIT
SWIFT_SDL_LICENSE_FILES = LICENSE
SWIFT_SDL_DEPENDENCIES = swift-foundation sdl3

# SDL 3's modules: SDL3Swift, and SDL3Image and SDL3Mixer, and the CSDL3TTF C
# module, when SDL_image, SDL_mixer and SDL_ttf are there for them.
SWIFT_SDL_LIBRARIES = SDL3Swift
SWIFT_SDL_C_MODULES = CSDL3

ifeq ($(BR2_PACKAGE_SDL3_IMAGE),y)
SWIFT_SDL_DEPENDENCIES += sdl3_image
SWIFT_SDL_LIBRARIES += SDL3Image
SWIFT_SDL_C_MODULES += CSDL3Image
SWIFT_SDL_CONF_OPTS += -DSDL3SWIFT_BUILD_IMAGE=ON
endif

ifeq ($(BR2_PACKAGE_SDL3_MIXER),y)
SWIFT_SDL_DEPENDENCIES += sdl3_mixer
SWIFT_SDL_LIBRARIES += SDL3Mixer
SWIFT_SDL_C_MODULES += CSDL3Mixer
SWIFT_SDL_CONF_OPTS += -DSDL3SWIFT_BUILD_MIXER=ON
endif

ifeq ($(BR2_PACKAGE_SDL3_TTF),y)
SWIFT_SDL_DEPENDENCIES += sdl3_ttf
SWIFT_SDL_C_MODULES += CSDL3TTF
SWIFT_SDL_CONF_OPTS += -DSDL3SWIFT_BUILD_TTF=ON
endif

$(eval $(swift-cmake-package))
