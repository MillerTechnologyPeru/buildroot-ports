################################################################################
#
# scenefx
#
################################################################################

# A release is for one release of wlroots: 0.5 is for 0.20.
SCENEFX_VERSION = 0.5
SCENEFX_SITE = $(call github,wlrfx,scenefx,$(SCENEFX_VERSION))
SCENEFX_LICENSE = MIT
SCENEFX_LICENSE_FILES = LICENSE
SCENEFX_INSTALL_STAGING = YES

SCENEFX_DEPENDENCIES = \
	host-pkgconf host-wayland \
	libdrm libegl libgbm libgles libxkbcommon pixman \
	wayland wayland-protocols wlroots

SCENEFX_CONF_OPTS = \
	-Dexamples=false \
	-Drenderers=gles2 \
	-Dcolor-management=disabled \
	-Dwerror=false

$(eval $(meson-package))
