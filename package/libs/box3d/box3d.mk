################################################################################
#
# box3d
#
################################################################################

# main: swift-scene's physics uses API newer than the one release (v0.1.0),
# such as b3BodyDef's fixedRotation.
BOX3D_VERSION = c49bcc63b0a4adabab43042cdcafd6cf9d5cedf3
BOX3D_SITE = $(call github,erincatto,box3d,$(BOX3D_VERSION))
BOX3D_LICENSE = MIT
BOX3D_LICENSE_FILES = LICENSE
BOX3D_INSTALL_STAGING = YES

# The library only, without the samples, benchmarks and tests, which fetch
# their own dependencies; and without the heavy validation the project turns
# on for every build but its releases.
BOX3D_CONF_OPTS = \
	-DBUILD_SHARED_LIBS=ON \
	-DBOX3D_SAMPLES=OFF \
	-DBOX3D_BENCHMARKS=OFF \
	-DBOX3D_DOCS=OFF \
	-DBOX3D_UNIT_TESTS=OFF \
	-DBOX3D_VALIDATE=OFF

$(eval $(cmake-package))
