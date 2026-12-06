################################################################################
#
# libretro-melonds-ds
#
################################################################################

# The commit and options upstream builds (OpenGL on, the CMake policy
# minimum for yamc). melonDS DS fetches melonDS and ten libraries with
# FetchContent at configure time; here each is a pinned download (the
# commits its cmake/FetchDependencies.cmake names), unpacked where
# FetchContent keeps its sources, and FETCHCONTENT_FULLY_DISCONNECTED makes
# the configure use them with no network, as devilutionx's does.

LIBRETRO_MELONDS_DS_VERSION = f394adbacb5722ee97c1b37c8064da9a25818310
LIBRETRO_MELONDS_DS_SITE = $(call github,JesseTG,melonds-ds,$(LIBRETRO_MELONDS_DS_VERSION))
LIBRETRO_MELONDS_DS_LICENSE = GPL-3.0+
LIBRETRO_MELONDS_DS_LICENSE_FILES = LICENSE
LIBRETRO_MELONDS_DS_DEPENDENCIES = libgl

# Buildroot configures in the source directory unless told otherwise, and
# melonDS's teakra refuses that ("In-source builds are not allowed").
LIBRETRO_MELONDS_DS_SUPPORTS_IN_SOURCE_BUILD = NO

# <FetchContent name, lowercase>:<GitHub owner/repo>:<commit>
LIBRETRO_MELONDS_DS_DEPS = \
	melonds:JesseTG/melonDS:16f127dbb587a73371827ce79689c5d237c4b59b \
	libretro-common:libretro/libretro-common:fa8a1b572a444fcb552007019f8caf68281108aa \
	embed-binaries:andoalon/embed-binaries:078b62beba97e8192c99bfb16d5e17220cfc7598 \
	glm:g-truc/glm:6f14f4792a0cde5d0cf2c910506724d61cb95834 \
	libslirp:JesseTG/libslirp-mirror:e61dbd459c8c06607b3a84694489427e8ec60f17 \
	pntr:robloach/pntr:a47fe167703b0ac3bfad00785b20b0dce6712509 \
	fmt:fmtlib/fmt:1be298e1bd68957e4cd352e1f676f00e07dcfb57 \
	yamc:yohhoy/yamc:4e015a7e8eb0d61c34e6928676c8c78881a72d73 \
	span-lite:martinmoene/span-lite:f63fe2974943b5f555b928b10d910e457fbb93d4 \
	date:HowardHinnant/date:179a6b921ccd6179b5b04dce812a89f71a51b4df \
	zlib:madler/zlib:da607da739fa6047df13e66a2af6b8bec7c2a498

# <repo>-<commit>.tar.gz
libretro-melonds-ds-tarball = $(lastword $(subst /, ,$(word 2,$(subst :, ,$(1)))))-$(word 3,$(subst :, ,$(1))).tar.gz

LIBRETRO_MELONDS_DS_EXTRA_DOWNLOADS = \
	$(foreach d,$(LIBRETRO_MELONDS_DS_DEPS),\
		https://github.com/$(word 2,$(subst :, ,$(d)))/archive/$(word 3,$(subst :, ,$(d)))/$(call libretro-melonds-ds-tarball,$(d)))

define LIBRETRO_MELONDS_DS_UNPACK_DEPS
	$(foreach d,$(LIBRETRO_MELONDS_DS_DEPS),
		mkdir -p $(LIBRETRO_MELONDS_DS_BUILDDIR)/_deps/$(word 1,$(subst :, ,$(d)))-src
		$(TAR) -xzf $(LIBRETRO_MELONDS_DS_DL_DIR)/$(call libretro-melonds-ds-tarball,$(d)) \
			--strip-components=1 \
			-C $(LIBRETRO_MELONDS_DS_BUILDDIR)/_deps/$(word 1,$(subst :, ,$(d)))-src
	)
endef
LIBRETRO_MELONDS_DS_POST_EXTRACT_HOOKS += LIBRETRO_MELONDS_DS_UNPACK_DEPS

LIBRETRO_MELONDS_DS_CONF_OPTS = \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
	-DFETCHCONTENT_FULLY_DISCONNECTED=ON \
	-DENABLE_OPENGL=ON \
	-DBUILD_TESTING=OFF \
	-DTRACY_ENABLE=OFF

# melonDS's JIT recompiles for ARM64 and x86_64 only.
ifeq ($(BR2_aarch64)$(BR2_x86_64),y)
LIBRETRO_MELONDS_DS_CONF_OPTS += -DENABLE_JIT=ON
else
LIBRETRO_MELONDS_DS_CONF_OPTS += -DENABLE_JIT=OFF
endif

define LIBRETRO_MELONDS_DS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 \
		$(LIBRETRO_MELONDS_DS_BUILDDIR)/src/libretro/melondsds_libretro.so \
		$(TARGET_DIR)/usr/lib/libretro/melondsds_libretro.so
endef

$(eval $(cmake-package))
