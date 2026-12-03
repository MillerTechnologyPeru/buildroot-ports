################################################################################
#
# zmusic
#
# The music library of the ZDoom engines, needed by Raze. Batocera packages
# 1.1.14; 1.3.0 bundles FluidSynth and its other synthesizers, so it needs
# neither FluidSynth nor GLib. libsndfile and mpg123 are loaded at run time
# (DYN_SNDFILE, DYN_MPG123), so they are runtime dependencies only, kept as
# build dependencies so that they are installed.
#
################################################################################

ZMUSIC_VERSION = 1.3.0
ZMUSIC_SITE = $(call github,ZDoom,ZMusic,$(ZMUSIC_VERSION))
ZMUSIC_LICENSE = GPL-3.0+, LGPL-2.1+, LGPL-3.0+, BSD-3-Clause
ZMUSIC_LICENSE_FILES = \
	licenses/zmusic.txt licenses/gplv3.txt licenses/lgplv21.txt \
	licenses/lgplv3.txt licenses/bsd.txt licenses/dumb.txt licenses/legal.txt
ZMUSIC_INSTALL_STAGING = YES
ZMUSIC_DEPENDENCIES = alsa-lib libsndfile mpg123 zlib

ZMUSIC_CONF_OPTS = -DBUILD_SHARED_LIBS=ON

$(eval $(cmake-package))
