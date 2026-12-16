################################################################################
#
# jxl-tools
#
# cjxl and djxl for the machine that builds the image, which turn JPEG XL
# pictures into ones every program reads. Buildroot's libjxl is for the target
# only, and so are its highway and brotli; the two are built in here, at the
# revisions this release of libjxl names in its deps.sh.
#
################################################################################

JXL_TOOLS_VERSION = 0.11.2
JXL_TOOLS_SOURCE = libjxl-$(JXL_TOOLS_VERSION).tar.gz
JXL_TOOLS_SITE = $(call github,libjxl,libjxl,v$(JXL_TOOLS_VERSION))
JXL_TOOLS_LICENSE = BSD-3-Clause
JXL_TOOLS_LICENSE_FILES = LICENSE PATENTS

JXL_TOOLS_HIGHWAY_VERSION = 457c891775a7397bdb0376bb1031e6e027af1c48
JXL_TOOLS_BROTLI_VERSION = 36533a866ed1ca4b75cf049f4521e4ec5fe24727
HOST_JXL_TOOLS_EXTRA_DOWNLOADS = \
	$(call github,google,highway,$(JXL_TOOLS_HIGHWAY_VERSION))/highway-$(JXL_TOOLS_HIGHWAY_VERSION).tar.gz \
	$(call github,google,brotli,$(JXL_TOOLS_BROTLI_VERSION))/brotli-$(JXL_TOOLS_BROTLI_VERSION).tar.gz

HOST_JXL_TOOLS_DEPENDENCIES = host-lcms2 host-libjpeg host-libpng host-pkgconf

define HOST_JXL_TOOLS_EXTRACT_THIRD_PARTY
	$(foreach library,highway brotli,
		mkdir -p $(@D)/third_party/$(library)
		$(TAR) --strip-components=1 -C $(@D)/third_party/$(library) \
			-xf $(HOST_JXL_TOOLS_DL_DIR)/$(library)-$(JXL_TOOLS_$(call UPPERCASE,$(library))_VERSION).tar.gz
	)
endef
HOST_JXL_TOOLS_POST_EXTRACT_HOOKS += HOST_JXL_TOOLS_EXTRACT_THIRD_PARTY

# Static, so that the two programs are all there is to install.
HOST_JXL_TOOLS_CONF_OPTS = \
	-DBUILD_SHARED_LIBS=OFF \
	-DBUILD_TESTING=OFF \
	-DJPEGXL_STATIC=OFF \
	-DJPEGXL_BUNDLE_LIBPNG=OFF \
	-DJPEGXL_ENABLE_BENCHMARK=OFF \
	-DJPEGXL_ENABLE_DOXYGEN=OFF \
	-DJPEGXL_ENABLE_EXAMPLES=OFF \
	-DJPEGXL_ENABLE_JNI=OFF \
	-DJPEGXL_ENABLE_JPEGLI=OFF \
	-DJPEGXL_ENABLE_MANPAGES=OFF \
	-DJPEGXL_ENABLE_OPENEXR=OFF \
	-DJPEGXL_ENABLE_SJPEG=OFF \
	-DJPEGXL_ENABLE_SKCMS=OFF \
	-DCMAKE_DISABLE_FIND_PACKAGE_GIF=ON

HOST_JXL_TOOLS_BUILD_OPTS = --target cjxl djxl

define HOST_JXL_TOOLS_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/tools/cjxl $(HOST_DIR)/bin/cjxl
	$(INSTALL) -D -m 0755 $(@D)/tools/djxl $(HOST_DIR)/bin/djxl
endef

$(eval $(host-cmake-package))
