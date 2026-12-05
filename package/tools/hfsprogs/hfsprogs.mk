################################################################################
#
# hfsprogs
#
################################################################################

# Apple's newfs_hfs and fsck_hfs (diskdev_cmds) as ported to Linux, with
# Debian's patches, which among other things build it with GCC.
HFSPROGS_VERSION = 540.1.linux3
HFSPROGS_SOURCE = hfsprogs_$(HFSPROGS_VERSION).orig.tar.gz
HFSPROGS_SITE = http://deb.debian.org/debian/pool/non-free/h/hfsprogs
HFSPROGS_DEBIAN = hfsprogs_$(HFSPROGS_VERSION)-6.debian.tar.xz
HFSPROGS_EXTRA_DOWNLOADS = $(HFSPROGS_DEBIAN)
HFSPROGS_LICENSE = APSL-2.0
HFSPROGS_LICENSE_FILES = debian/copyright
HFSPROGS_DEPENDENCIES = openssl

define HFSPROGS_EXTRACT_DEBIAN
	$(XZCAT) $(HFSPROGS_DL_DIR)/$(HFSPROGS_DEBIAN) | $(TAR) -C $(@D) $(TAR_OPTIONS) -
endef
HFSPROGS_POST_EXTRACT_HOOKS += HFSPROGS_EXTRACT_DEBIAN

define HFSPROGS_APPLY_DEBIAN_PATCHES
	$(APPLY_PATCHES) $(@D) $(@D)/debian/patches \*.patch
endef
HFSPROGS_PRE_PATCH_HOOKS += HFSPROGS_APPLY_DEBIAN_PATCHES

# Pre-C23 sources; and GCC finds undefined behaviour in a byte-swapping loop
# (hfs_endian.c), which it must not then optimize on.
HFSPROGS_CFLAGS = $(TARGET_CFLAGS) -std=gnu17 -fno-aggressive-loop-optimizations

define HFSPROGS_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) CFLAGS="$(HFSPROGS_CFLAGS)" \
		$(MAKE1) -C $(@D)
endef

# Under the names Linux gives file system tools
define HFSPROGS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/newfs_hfs.tproj/newfs_hfs \
		$(TARGET_DIR)/usr/sbin/mkfs.hfsplus
	$(INSTALL) -D -m 0755 $(@D)/fsck_hfs.tproj/fsck_hfs \
		$(TARGET_DIR)/usr/sbin/fsck.hfsplus
endef

$(eval $(generic-package))
