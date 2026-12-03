################################################################################
#
# mead
#
################################################################################

# Upstream has no releases; this is master.
MEAD_VERSION = 0804d48ab34b9d8979db0f79057eddba46e373a7
MEAD_SITE = $(call github,MillerTechnologyPeru,Mead,$(MEAD_VERSION))
MEAD_LICENSE = MIT
MEAD_LICENSE_FILES = LICENSE
MEAD_DEPENDENCIES = swift swift-foundation wayland

# The loader, the Google sign-in tool, and the libraries that stand in for
# Android's (bionic, libandroid and libart, EGL and GLES, Vulkan, OpenSL ES)
# and run Java on ART. Built by SwiftPM, as Perry is; swift-syntax (its
# macros) and swift-java-jni-core are SwiftPM's own dependencies.
MEAD_EXECUTABLES = mead mead-google-login
MEAD_LIBRARIES = \
	MeadBionic MeadDLBio MeadART MeadAndroid MeadEGL MeadVulkan MeadOpenSLES

MEAD_SWIFTPM_DIR = $(@D)/.build/release

# The SwiftPM destination file, which a tree seeded from a toolchain release
# lacks (swift.mk), written before the build as Perry's is.
MEAD_PRE_BUILD_HOOKS += SWIFT_GENERATE_DESTINATION_FILE

# As Perry: the native build system, because swift-build ignores
# --destination; and SwiftPM pointed at the staging tree's .pc files, so it
# never finds the build machine's Wayland.
MEAD_SWIFTPM_ENV = \
	PATH=$(BR_PATH):$(SWIFT_NATIVE_PATH) \
	PKG_CONFIG_SYSROOT_DIR=$(STAGING_DIR) \
	PKG_CONFIG_LIBDIR=$(STAGING_DIR)/usr/lib/pkgconfig:$(STAGING_DIR)/usr/share/pkgconfig \
	PKG_CONFIG_PATH=$(STAGING_DIR)/usr/lib/pkgconfig:$(STAGING_DIR)/usr/share/pkgconfig

MEAD_SWIFTPM = \
	$(SWIFT_NATIVE_PATH)/swift build \
		--build-system native \
		--destination $(SWIFT_DESTINATION_FILE) \
		--configuration release \
		-j $(PARALLEL_JOBS)

define MEAD_BUILD_CMDS
	$(foreach product,$(MEAD_EXECUTABLES) $(MEAD_LIBRARIES),
		cd $(@D) && $(MEAD_SWIFTPM_ENV) $(MEAD_SWIFTPM) --product $(product)
	)
endef

# mead finds its providers in its own directory, which /proc/self/exe names
# through the symbolic link, as Perry's loader does.
define MEAD_INSTALL_TARGET_CMDS
	$(foreach exe,$(MEAD_EXECUTABLES),
		$(INSTALL) -D -m 0755 $(MEAD_SWIFTPM_DIR)/$(exe) $(TARGET_DIR)/usr/lib/mead/$(exe)
		ln -sf ../lib/mead/$(exe) $(TARGET_DIR)/usr/bin/$(exe)
	)
	$(INSTALL) -D -m 0755 -t $(TARGET_DIR)/usr/lib/mead \
		$(foreach lib,$(MEAD_LIBRARIES),$(MEAD_SWIFTPM_DIR)/lib$(lib).so)
endef

$(eval $(generic-package))
