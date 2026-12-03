################################################################################
#
# stardewvalley
#
################################################################################

# PortMaster's "Stardew Valley Compatibility" port, for its MonoGame build,
# patches (StardewPatches.dll, by Johnny on Flame) and loader; its Mono,
# gl4es and native libraries are aarch64 builds and are left out. The game
# comes from BR2_PACKAGE_STARDEWVALLEY_GAME_DIR.
STARDEWVALLEY_VERSION = 2026-06-22_1100
STARDEWVALLEY_SOURCE = stardewvalley.zip
STARDEWVALLEY_SITE = https://github.com/PortsMaster/PortMaster-New/releases/download/$(STARDEWVALLEY_VERSION)
STARDEWVALLEY_LICENSE = BSD-2-Clause (patches), MS-PL (MonoGame), proprietary (game)
STARDEWVALLEY_LICENSE_FILES = stardewvalley/LICENSE.Patch.txt stardewvalley/LICENSE.MonoGame.txt
STARDEWVALLEY_REDISTRIBUTE = NO
STARDEWVALLEY_DEPENDENCIES = mono sdl2 openal lz4

STARDEWVALLEY_GAME_DIR = $(call qstrip,$(BR2_PACKAGE_STARDEWVALLEY_GAME_DIR))

ifeq ($(BR_BUILDING),y)
ifeq ($(BR2_PACKAGE_STARDEWVALLEY),y)
ifeq ($(STARDEWVALLEY_GAME_DIR),)
$(error BR2_PACKAGE_STARDEWVALLEY_GAME_DIR is empty: set it to your copy of Stardew Valley 1.5.6, the compatibility build)
endif
endif
endif

define STARDEWVALLEY_EXTRACT_CMDS
	$(UNZIP) -d $(@D) $(STARDEWVALLEY_DL_DIR)/$(STARDEWVALLEY_SOURCE)
endef

# The game: the 1.5.6 compatibility build, not 1.6 (.NET 6).
define STARDEWVALLEY_CHECK_GAME
	@if [ ! -d "$(STARDEWVALLEY_GAME_DIR)/Content" ] || \
	    { [ ! -f "$(STARDEWVALLEY_GAME_DIR)/Stardew Valley.exe" ] && \
	      [ ! -f "$(STARDEWVALLEY_GAME_DIR)/StardewValley.exe" ]; }; then \
		echo "stardewvalley: $(STARDEWVALLEY_GAME_DIR) is not Stardew Valley 1.5.6 (the compatibility build):"; \
		echo "  no Content/ and Stardew Valley.exe there. Version 1.6 (Stardew Valley.dll) does not run on Mono."; \
		exit 1; \
	fi
endef
STARDEWVALLEY_PRE_BUILD_HOOKS += STARDEWVALLEY_CHECK_GAME

define STARDEWVALLEY_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -fPIC -shared \
		-o $(@D)/libret0.so $(STARDEWVALLEY_PKGDIR)/src/ret0.c
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -fPIC -shared \
		-o $(@D)/liblwjgl_lz4.so $(STARDEWVALLEY_PKGDIR)/src/lwjgl_lz4.c -llz4
endef

# Installed as the port's script arranges it at its first run: the game's
# System.Data assemblies join the port's, and its own MonoGame and System
# assemblies give way to the port's and Mono's. Its native libraries and
# bundled runtime are x86_64 builds, and go too.
define STARDEWVALLEY_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/share/stardewvalley
	$(INSTALL) -d $(TARGET_DIR)/usr/share/stardewvalley/dlls \
		$(TARGET_DIR)/usr/share/stardewvalley/gamedata
	$(INSTALL) -m 0644 $(@D)/stardewvalley/SVLoader.exe \
		$(TARGET_DIR)/usr/share/stardewvalley/
	cd $(@D)/stardewvalley/dlls && \
		for f in *.dll *.config; do \
			$(INSTALL) -m 0644 "$$f" $(TARGET_DIR)/usr/share/stardewvalley/dlls/ || exit 1; \
		done
	cp -R "$(STARDEWVALLEY_GAME_DIR)"/. $(TARGET_DIR)/usr/share/stardewvalley/gamedata/
	cd $(TARGET_DIR)/usr/share/stardewvalley/gamedata && \
		for f in System.Data*.dll; do \
			[ -f "$$f" ] && mv "$$f" ../dlls/; \
		done; \
		rm -rf MonoGame.Framework.* System*.dll \
			*.so *.so.* *.dylib *.bin.* StardewValley lib lib64 \
			mono mono.* Mono.Posix.dll Mono.Security.dll mscorlib.dll
	if [ -f "$(TARGET_DIR)/usr/share/stardewvalley/gamedata/Stardew Valley.exe" ]; then \
		$(INSTALL) -m 0644 "$(@D)/stardewvalley/dlls/Stardew Valley.exe.config" \
			$(TARGET_DIR)/usr/share/stardewvalley/gamedata/; \
	fi
	$(INSTALL) -D -m 0755 $(@D)/libret0.so \
		$(TARGET_DIR)/usr/lib/stardewvalley/libret0.so
	$(INSTALL) -D -m 0755 $(@D)/liblwjgl_lz4.so \
		$(TARGET_DIR)/usr/lib/stardewvalley/liblwjgl_lz4.so
	$(INSTALL) -D -m 0755 $(STARDEWVALLEY_PKGDIR)/files/StardewValley.sh \
		"$(TARGET_DIR)/usr/share/roms-homebrew/ports/Stardew Valley.sh"
endef

$(eval $(generic-package))
