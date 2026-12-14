################################################################################
#
# steam
#
# Valve's Steam launcher, distributed as a Debian package. The .deb is an ar
# archive whose data.tar.xz holds /usr/bin/steam (a bash bootstrap) and
# /usr/lib/steam. The real client and the Steam Runtime are fetched at first
# launch, so only the launcher is installed here.
#
################################################################################

STEAM_VERSION = 1.0.0.85
STEAM_SOURCE = steam-launcher_$(STEAM_VERSION)_amd64.deb
STEAM_SITE = https://repo.steampowered.com/steam/archive/stable
STEAM_LICENSE = Steam License Agreement (proprietary)
# Proprietary: do not include the source in a redistributed image.
STEAM_REDISTRIBUTE = NO

# Unpack the .deb: extract the ar members, then its data tarball.
define STEAM_EXTRACT_CMDS
	cd $(@D) && ar x $(STEAM_DL_DIR)/$(STEAM_SOURCE)
	$(TAR) -C $(@D) -xf $(@D)/data.tar.xz
	rm -f $(@D)/data.tar.xz $(@D)/control.tar.* $(@D)/debian-binary
endef

# The directory is replaced, not copied over: cp -a into one that is
# already there, on a reinstall, puts the new copy inside the old, as
# /usr/lib/steam/steam, and leaves the old launcher in use.
define STEAM_INSTALL_TARGET_CMDS
	cp -a $(@D)/usr/bin/steam $(TARGET_DIR)/usr/bin/steam
	rm -rf $(TARGET_DIR)/usr/lib/steam
	cp -a $(@D)/usr/lib/steam $(TARGET_DIR)/usr/lib/steam
	$(INSTALL) -D -m 0755 $(STEAM_PKGDIR)/steam-run \
		$(TARGET_DIR)/usr/bin/steam-run
	$(INSTALL) -D -m 0755 $(STEAM_PKGDIR)/steam-arm64-install \
		$(TARGET_DIR)/usr/bin/steam-arm64-install
	$(STEAM_INSTALL_DESKTOP_ENTRY)
endef

# Valve's desktop entry and icons, so Steam is listed with the other apps
# (the dock, menu bar and app menu read /usr/share/applications). Its
# commands go through steam-run, which sets up the session Steam expects;
# the first launch unpacks the bundled bootstrap into the user's home and
# downloads the client from there.
STEAM_ICON_SIZES = 16 24 32 48 256

define STEAM_INSTALL_DESKTOP_ENTRY
	sed 's|^Exec=/usr/bin/steam |Exec=/usr/bin/steam-run |' \
		$(@D)/usr/share/applications/steam.desktop > $(@D)/steam-run.desktop
	$(INSTALL) -D -m 0644 $(@D)/steam-run.desktop \
		$(TARGET_DIR)/usr/share/applications/steam.desktop
	$(foreach size,$(STEAM_ICON_SIZES),
		$(INSTALL) -D -m 0644 \
			$(@D)/usr/share/icons/hicolor/$(size)x$(size)/apps/steam.png \
			$(TARGET_DIR)/usr/share/icons/hicolor/$(size)x$(size)/apps/steam.png
	)
	$(INSTALL) -D -m 0644 $(@D)/usr/share/pixmaps/steam.png \
		$(TARGET_DIR)/usr/share/pixmaps/steam.png
endef

$(eval $(generic-package))
