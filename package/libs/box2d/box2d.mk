################################################################################
#
# box2d
#
################################################################################

BOX2D_VERSION = v3.2.0
BOX2D_SITE = $(call github,erincatto,box2d,$(BOX2D_VERSION))
BOX2D_LICENSE = MIT
BOX2D_LICENSE_FILES = LICENSE
BOX2D_INSTALL_STAGING = YES

# The library only, without the samples, benchmarks and tests, which fetch
# their own dependencies; and without the heavy validation the project turns
# on for every build but its releases.
BOX2D_CONF_OPTS = \
	-DBUILD_SHARED_LIBS=ON \
	-DBOX2D_SAMPLES=OFF \
	-DBOX2D_BENCHMARKS=OFF \
	-DBOX2D_DOCS=OFF \
	-DBOX2D_UNIT_TESTS=OFF \
	-DBOX2D_VALIDATE=OFF

$(eval $(cmake-package))
