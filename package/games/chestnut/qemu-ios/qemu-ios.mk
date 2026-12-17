################################################################################
#
# qemu-ios
#
# Chestnut's engine: the blake-lucas fork of qemu-ios (QEMU with the iPod
# touch, iPhone and iPad boards), built as libqemu-arm.so, the library the
# desktop app's workers load. Releases of the app and the engine come from
# the default branches of both repositories and are tagged together, so the
# pin is the head of main (tagged lighttouch-v0.0.16, the engine of
# Chestnut v0.0.16). The engine's ABI headers are vendored in the app
# (crates/lighttouch-sys/engine-include), so bump the two together.
#
# The build is contrib/portable/build-engine.py's, with Buildroot's
# libraries in place of its private prefixes: configure for arm-softmmu
# with only the "portable" device set, build qemu-system-arm with ninja
# keeping its response file, then contrib/portable/make-shared.py relinks
# that link as a shared library exporting only qemu_ios_*.
#
################################################################################

QEMU_IOS_VERSION = caccc2bd009c066718695ef20ac83e3541c45fcb
QEMU_IOS_SITE = $(call github,blake-lucas,qemu-ios,$(QEMU_IOS_VERSION))
QEMU_IOS_LICENSE = GPL-2.0, LGPL-2.1, MIT, BSD-3-Clause, BSD-2-Clause, Others/BSD-1c
QEMU_IOS_LICENSE_FILES = COPYING COPYING.LIB

# GitHub's archive leaves out what meson would fetch into subprojects/, and
# configure stops without it. These are the commits the fork's .wrap files
# name: keycodemapdb (keyboard tables, needed by every system emulator),
# berkeley-softfloat-3 and berkeley-testfloat-3 (only for tests/fp, but
# meson reads tests/ whatever is built), from QEMU's GitHub mirrors, and
# libslirp. libfdt comes from Buildroot's dtc instead.
QEMU_IOS_KEYCODEMAPDB_VERSION = f5772a62ec52591ff6870b7e8ef32482371f22c6
QEMU_IOS_SOFTFLOAT_VERSION = b64af41c3276f97f0e181920400ee056b9c88037
QEMU_IOS_TESTFLOAT_VERSION = e7af9751d9f9fd3b47911f51a5cfd08af256a9ab
QEMU_IOS_SLIRP_VERSION = d09dc9a70360ee7838acccbd234ab83f3b9b37a5

QEMU_IOS_KEYCODEMAPDB_SOURCE = keycodemapdb-$(QEMU_IOS_KEYCODEMAPDB_VERSION).tar.gz
QEMU_IOS_SOFTFLOAT_SOURCE = berkeley-softfloat-3-$(QEMU_IOS_SOFTFLOAT_VERSION).tar.gz
QEMU_IOS_TESTFLOAT_SOURCE = berkeley-testfloat-3-$(QEMU_IOS_TESTFLOAT_VERSION).tar.gz
QEMU_IOS_SLIRP_SOURCE = libslirp-$(QEMU_IOS_SLIRP_VERSION).tar.gz

QEMU_IOS_EXTRA_DOWNLOADS = \
	$(call github,qemu,keycodemapdb,$(QEMU_IOS_KEYCODEMAPDB_VERSION))/$(QEMU_IOS_KEYCODEMAPDB_SOURCE) \
	$(call github,qemu,berkeley-softfloat-3,$(QEMU_IOS_SOFTFLOAT_VERSION))/$(QEMU_IOS_SOFTFLOAT_SOURCE) \
	$(call github,qemu,berkeley-testfloat-3,$(QEMU_IOS_TESTFLOAT_VERSION))/$(QEMU_IOS_TESTFLOAT_SOURCE) \
	https://gitlab.freedesktop.org/slirp/libslirp/-/archive/$(QEMU_IOS_SLIRP_VERSION)/$(QEMU_IOS_SLIRP_SOURCE)

# libslirp and keycodemapdb are compiled into the engine; the float
# libraries are not.
QEMU_IOS_LICENSE += , BSD-3-Clause (libslirp), GPL-2.0+ or BSD-3-Clause (keycodemapdb)
QEMU_IOS_LICENSE_FILES += \
	subprojects/slirp/COPYRIGHT \
	subprojects/slirp/LICENSE \
	subprojects/keycodemapdb/LICENSE.GPL2 \
	subprojects/keycodemapdb/LICENSE.BSD

# The QEMU configure step's dependencies are Buildroot's qemu's (host-meson
# and the Python packages its venv set-up needs), plus the engine's own
# libraries: pixman for the display, libgcrypt for the Apple AES and PKE
# models (QEMU_IOS_PORTABLE_CRYPTO), libfdt for the ARM boards and FFmpeg
# for the boards' AAC audio and the app's media import.
QEMU_IOS_DEPENDENCIES = \
	host-meson \
	host-pkgconf \
	host-python3 \
	host-python-distlib \
	host-python-setuptools \
	host-python-wheel \
	dtc \
	ffmpeg \
	libgcrypt \
	libglib2 \
	pixman \
	zlib

# The guest's OpenGL ES is drawn on the host through EGL with a desktop
# (compatibility profile) OpenGL context. Without both, meson builds the
# stub renderer and the guest falls back to software drawing.
ifeq ($(BR2_PACKAGE_HAS_LIBEGL)$(BR2_PACKAGE_HAS_LIBGL),yy)
QEMU_IOS_DEPENDENCIES += libegl libgl
endif

# The meson fallback for slirp is the subproject even where a libslirp is
# installed: the engine needs slirp_set_restricted() and the DNS forwarding
# the fork's patches add (Settings > Network's restricted and LAN modes),
# which no released libslirp has. Meson applies a wrap's diff_files only
# when it downloads the wrap itself, so the patches are applied here, in
# the order slirp.wrap lists them. The float libraries' meson files come
# from packagefiles/ the same way.
QEMU_IOS_SLIRP_PATCHES = \
	libslirp-set-restricted.patch \
	libslirp-windows.patch \
	libslirp-restricted-dns.patch \
	libslirp-unix-hup.patch \
	libslirp-restricted-dhcp.patch

define QEMU_IOS_EXTRACT_SUBPROJECTS
	mkdir -p $(@D)/subprojects/keycodemapdb $(@D)/subprojects/berkeley-softfloat-3 \
		$(@D)/subprojects/berkeley-testfloat-3 $(@D)/subprojects/slirp
	$(call suitable-extractor,$(QEMU_IOS_KEYCODEMAPDB_SOURCE)) \
		$(QEMU_IOS_DL_DIR)/$(QEMU_IOS_KEYCODEMAPDB_SOURCE) | \
		$(TAR) --strip-components=1 -C $(@D)/subprojects/keycodemapdb $(TAR_OPTIONS) -
	$(call suitable-extractor,$(QEMU_IOS_SOFTFLOAT_SOURCE)) \
		$(QEMU_IOS_DL_DIR)/$(QEMU_IOS_SOFTFLOAT_SOURCE) | \
		$(TAR) --strip-components=1 -C $(@D)/subprojects/berkeley-softfloat-3 $(TAR_OPTIONS) -
	$(call suitable-extractor,$(QEMU_IOS_TESTFLOAT_SOURCE)) \
		$(QEMU_IOS_DL_DIR)/$(QEMU_IOS_TESTFLOAT_SOURCE) | \
		$(TAR) --strip-components=1 -C $(@D)/subprojects/berkeley-testfloat-3 $(TAR_OPTIONS) -
	$(call suitable-extractor,$(QEMU_IOS_SLIRP_SOURCE)) \
		$(QEMU_IOS_DL_DIR)/$(QEMU_IOS_SLIRP_SOURCE) | \
		$(TAR) --strip-components=1 -C $(@D)/subprojects/slirp $(TAR_OPTIONS) -
	cp $(@D)/subprojects/packagefiles/berkeley-softfloat-3/* $(@D)/subprojects/berkeley-softfloat-3/
	cp $(@D)/subprojects/packagefiles/berkeley-testfloat-3/* $(@D)/subprojects/berkeley-testfloat-3/
endef
QEMU_IOS_POST_EXTRACT_HOOKS += QEMU_IOS_EXTRACT_SUBPROJECTS

define QEMU_IOS_PATCH_SLIRP
	$(foreach p,$(QEMU_IOS_SLIRP_PATCHES),\
		$(APPLY_PATCHES) $(@D)/subprojects/slirp \
			$(@D)/subprojects/packagefiles $(p) || exit 1$(sep))
endef
QEMU_IOS_POST_PATCH_HOOKS += QEMU_IOS_PATCH_SLIRP

# build-engine.py's options. Everything not asked for is off
# (--without-default-features); there are no audio drivers because the
# app plays the engine's audio itself. -fPIC and no PIE because the
# objects are relinked into a shared library.
QEMU_IOS_CONF_OPTS = \
	--prefix=/usr \
	--cross-prefix=$(TARGET_CROSS) \
	--python=$(HOST_DIR)/bin/python3 \
	--ninja=$(HOST_DIR)/bin/ninja \
	--target-list=arm-softmmu \
	--without-default-features \
	--without-default-devices \
	--with-devices-arm=portable \
	--enable-tcg \
	--enable-pixman \
	--enable-gcrypt \
	--enable-slirp \
	--enable-fdt=system \
	--audio-drv-list= \
	--disable-containers \
	--disable-docs \
	--disable-download \
	--disable-tools \
	--disable-werror \
	--disable-pie \
	--extra-cflags="-fPIC -DQEMU_IOS_PORTABLE_CRYPTO"

# As Buildroot's qemu: CPP is called like the compiler, and the TARGET_DIR
# from the environment must not reach QEMU's build.
define QEMU_IOS_CONFIGURE_CMDS
	unset TARGET_DIR; \
	cd $(@D) && \
		LIBS='-lrt -lm' \
		$(TARGET_CONFIGURE_OPTS) \
		$(TARGET_CONFIGURE_ARGS) \
		CPP="$(TARGET_CC) -E" \
		./configure $(QEMU_IOS_CONF_OPTS)
endef

# -d keeprsp keeps the link's response file, which make-shared.py reads to
# repeat the link. QEMU_IOS_REVISION stands in for the git checkout the
# script otherwise asks for the commit (see the patch).
define QEMU_IOS_BUILD_CMDS
	unset TARGET_DIR; \
	$(TARGET_MAKE_ENV) $(HOST_DIR)/bin/ninja -C $(@D)/build \
		-j$(PARALLEL_JOBS) -d keeprsp qemu-system-arm
	unset TARGET_DIR; \
	cd $(@D)/build && \
		$(TARGET_MAKE_ENV) QEMU_IOS_REVISION=$(QEMU_IOS_VERSION) \
		$(HOST_DIR)/bin/python3 $(@D)/contrib/portable/make-shared.py $(@D)/build
endef

# Where the app looks for its resources in an install prefix
# (lighttouch_core::paths::Resources: ../lib/lighttouch from the
# executable), and where firmwarekit, installed beside it, finds the
# engine for its preparation boots.
define QEMU_IOS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/libqemu-arm.so \
		$(TARGET_DIR)/usr/lib/lighttouch/libqemu-arm.so
endef

$(eval $(generic-package))
