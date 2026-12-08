################################################################################
#
# swift-pef
#
################################################################################

# Upstream has no releases; this is master.
SWIFT_PEF_VERSION = 36ad6fcd8ca6281bd558c7ff557251339087ad2f
SWIFT_PEF_SITE = $(call github,MillerTechnologyPeru,swift-pef,$(SWIFT_PEF_VERSION))
SWIFT_PEF_LICENSE = MIT
SWIFT_PEF_LICENSE_FILES = LICENSE
SWIFT_PEF_DEPENDENCIES = swift-foundation swift-binary-parsing

SWIFT_PEF_LIBRARIES = PEFKit PPC32Core

# PEFKit imports CResourceIO, which the project installs in the resource
# directory.
SWIFT_PEF_C_MODULES = CResourceIO

ifeq ($(BR2_PACKAGE_SWIFT_PEF_BLUEBOX),y)
SWIFT_PEF_DEPENDENCIES += swift-graphite swift-argument-parser
SWIFT_PEF_EXECUTABLES = bluebox
# Graphite's FreeType module includes <ft2build.h>, which FreeType installs
# under include/freetype2.
SWIFT_PEF_SWIFT_FLAGS = -Xcc -I$(STAGING_DIR)/usr/include/freetype2
SWIFT_PEF_CONF_OPTS = -DPEFKIT_BUILD_BLUEBOX=ON
else
SWIFT_PEF_CONF_OPTS = -DPEFKIT_BUILD_BLUEBOX=OFF
endif

$(eval $(swift-cmake-package))
