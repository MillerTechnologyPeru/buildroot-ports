################################################################################
#
# emulationstation
#
# Emulator frontend. Tracked by commit rather than a release tag: the fork does
# not publish tags, so pin the revision explicitly and bump it deliberately.
#
# The distro-specific build flags of the upstream fork (its own directory
# layout and menu entries) are deliberately left off, so the frontend uses its
# generic paths and reads its configuration from the user's home directory.
#
################################################################################

EMULATIONSTATION_VERSION = c415efc8801a219169d33ea46376a7cf2369f3ba
EMULATIONSTATION_SITE = https://github.com/ROCKNIX/emulationstation-next.git
EMULATIONSTATION_SITE_METHOD = git
EMULATIONSTATION_GIT_SUBMODULES = YES
EMULATIONSTATION_LICENSE = MIT
EMULATIONSTATION_LICENSE_FILES = LICENSE.md

# No boost: this fork dropped it (nothing in its CMake references Boost),
# so it is deliberately absent from the selects and dependencies.
EMULATIONSTATION_DEPENDENCIES = \
	host-pkgconf sdl2 sdl2_mixer freetype freeimage libcurl \
	rapidjson pugixml vlc alsa-lib

# libudev is an optional probe (light-gun support); depend on it when the
# config has it so the feature set does not vary with build order.
ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
EMULATIONSTATION_DEPENDENCIES += udev
endif

EMULATIONSTATION_CONF_OPTS = \
	-DCEC=0 \
	-DDISABLE_KODI=1 \
	-DENABLE_FILEMANAGER=0 \
	-DUSE_SYSTEM_PUGIXML=1

# Desktop GL where it exists, GLES otherwise; the frontend needs one of them.
ifeq ($(BR2_PACKAGE_HAS_LIBGL),y)
EMULATIONSTATION_DEPENDENCIES += libgl libglu
EMULATIONSTATION_CONF_OPTS += -DGL=1
else
EMULATIONSTATION_DEPENDENCIES += libgles
EMULATIONSTATION_CONF_OPTS += -DGLES2=1
endif

# Audio and volume through ALSA rather than PulseAudio: ALSA's default PCM and
# mixer are PipeWire's (see /etc/alsa/conf.d), and the image has no libpulse
# for the PulseAudio build to link.
EMULATIONSTATION_CONF_OPTS += -DENABLE_PULSE=0

# Squashfs app images (see the overlay's es-launch): entries in the Apps/
# Games/Tools groups can be .squashfs bundles that get loop-mounted at
# launch, batocera-style. The board kernel defconfigs do not carry loop or
# squashfs, so enable them whenever the frontend is in the image - xz and
# zstd cover the compressors mksquashfs realistically produces.
define EMULATIONSTATION_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_BLK_DEV_LOOP)
	$(call KCONFIG_ENABLE_OPT,CONFIG_SQUASHFS)
	$(call KCONFIG_ENABLE_OPT,CONFIG_SQUASHFS_XZ)
	$(call KCONFIG_ENABLE_OPT,CONFIG_SQUASHFS_ZSTD)
endef

# The frontend finds its built-in resources (fonts, icons, menu sounds) next
# to its own executable, which it takes from argv[0] - and the session starts
# it by bare name, which resolves to nothing. Install the real binary with the
# resources under /usr/share/emulationstation and put a wrapper on PATH that
# execs it by absolute path. Without this the frontend has no fonts and draws
# the system carousel as an empty white band.
define EMULATIONSTATION_INSTALL_RESOURCES
	$(INSTALL) -d $(TARGET_DIR)/usr/share/emulationstation
	mv $(TARGET_DIR)/usr/bin/emulationstation \
		$(TARGET_DIR)/usr/share/emulationstation/emulationstation
	rm -rf $(TARGET_DIR)/usr/share/emulationstation/resources
	cp -a $(@D)/resources $(TARGET_DIR)/usr/share/emulationstation/resources
	rm -f $(TARGET_DIR)/usr/share/emulationstation/resources/*.py
	printf '#!/bin/sh\nexec /usr/share/emulationstation/emulationstation "$$@"\n' \
		> $(TARGET_DIR)/usr/bin/emulationstation
	chmod 0755 $(TARGET_DIR)/usr/bin/emulationstation
endef
EMULATIONSTATION_POST_INSTALL_TARGET_HOOKS += EMULATIONSTATION_INSTALL_RESOURCES

$(eval $(cmake-package))
