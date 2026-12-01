################################################################################
#
# nvsetenv
#
################################################################################

# Debian's pmac-utils, which is where nvsetenv lives; only debian-ports
# still builds it, so the source comes from snapshot.debian.org. Debian's
# revision adds the NewWorld NVRAM layout (nwnvsetenv.c) that every Mac
# since the G3 has.
NVSETENV_VERSION = 1.1.3
NVSETENV_DEBIAN_REVISION = 27
NVSETENV_SOURCE = pmac-utils_$(NVSETENV_VERSION).orig.tar.gz
NVSETENV_SITE = https://snapshot.debian.org/archive/debian/20160406T040518Z/pool/main/p/pmac-utils
NVSETENV_PATCH = pmac-utils_$(NVSETENV_VERSION)-$(NVSETENV_DEBIAN_REVISION).diff.gz
NVSETENV_LICENSE = GPL-2.0+
NVSETENV_LICENSE_FILES = COPYING

# powerpc-utils installs its own /usr/sbin/nvsetenv, a wrapper around IBM's
# nvram. Installing after it puts the PowerMac one in its place.
ifeq ($(BR2_PACKAGE_POWERPC_UTILS),y)
NVSETENV_DEPENDENCIES += powerpc-utils
endif

# Only nvsetenv: the rest of pmac-utils drives hardware of the PowerMacs
# before the iBook G4 (ADB mice, AWACS sound, the floppy drive).
define NVSETENV_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) nvsetenv \
		CC="$(TARGET_CC)" \
		CFLAGS="$(TARGET_CFLAGS) -fsigned-char -D_GNU_SOURCE" \
		LDFLAGS="$(TARGET_LDFLAGS)"
endef

define NVSETENV_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/nvsetenv $(TARGET_DIR)/usr/sbin/nvsetenv
endef

$(eval $(generic-package))
