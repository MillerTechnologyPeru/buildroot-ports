################################################################################
#
# cacao-shell
#
################################################################################

# Upstream has no releases; this is master.
CACAO_SHELL_VERSION = bdb054429cfad5b5f3d8ff6ca0a3e7826617185f
CACAO_SHELL_SITE = $(call github,MillerTechnologyPeru,swift-linux-shell,$(CACAO_SHELL_VERSION))
CACAO_SHELL_LICENSE = MIT
CACAO_SHELL_LICENSE_FILES = LICENSE
CACAO_SHELL_DEPENDENCIES = \
	cacao silica swift-argument-parser swift-dbus swift-sdl swift-foundation \
	dbus libinput libxkbcommon linux-pam pixman pulseaudio seatd wayland wlroots

ifeq ($(BR2_PACKAGE_CACAO_SHELL_GREETD),y)
CACAO_SHELL_DEPENDENCIES += greetd
endif

# Title bars are drawn with Silica's Cairo backend, as Cacao's own windows
# are: loading it loads the Cairo module and its C modules, whose headers
# cairo and FreeType install in their own directories.
CACAO_SHELL_SWIFT_FLAGS = \
	-Xcc -I$(STAGING_DIR)/usr/include/cairo \
	-Xcc -I$(STAGING_DIR)/usr/include/freetype2

# The menu bar and dock, screenshots, the lock screen and the login screen,
# and the compositor. The cursor theme is made by running a tool built for
# the system the shell is meant for, which a cross build cannot do; CMake
# leaves it out when it detects the cross build.
CACAO_SHELL_CONF_OPTS = \
	-DCACAO_SHELL_BUILD_APPS=ON \
	-DCACAO_SHELL_BUILD_COMPOSITOR=ON

# CacaoShellKit is the one shared library; the rest, CacaoDrawing among
# them, are static and linked into the executables.
CACAO_SHELL_LIBRARIES = CacaoShellKit

CACAO_SHELL_EXECUTABLES = \
	CacaoWindowServer CacaoMenuBar CacaoDock CacaoSettings \
	CacaoLockScreen CacaoLogin CacaoScreenshot

# A second compositor, with rounded corners and blur. CacaoWindowServer hands
# over to it, and it hands back on a machine with no GPU.
ifeq ($(BR2_PACKAGE_CACAO_SHELL_EFFECTS),y)
CACAO_SHELL_DEPENDENCIES += libegl libgbm scenefx
CACAO_SHELL_CONF_OPTS += -DCACAO_SHELL_SCENEFX=ON
CACAO_SHELL_EXECUTABLES += CacaoWindowServerEffects
else
CACAO_SHELL_CONF_OPTS += -DCACAO_SHELL_SCENEFX=OFF
endif

# Beyond the libraries and executables: the session scripts and entries, the
# portal and D-Bus registrations, Screenshot's app entry, the programs
# allowed to capture the screen, the lock screen's PAM service, and the sway
# fallback session's configuration. What the build installed in staging is
# what the project's install rules put where they belong.
define CACAO_SHELL_INSTALL_TARGET_CMDS
	$(foreach library,$(CACAO_SHELL_LIBRARIES),\
		$(INSTALL) -D -m 0755 \
			$(STAGING_DIR)/usr/lib/swift/$(SWIFT_LIB_SUBDIR)/lib$(library).so \
			$(TARGET_DIR)/usr/lib/lib$(library).so$(sep))
	$(foreach executable,$(CACAO_SHELL_EXECUTABLES),\
		$(INSTALL) -D -m 0755 $(STAGING_DIR)/usr/bin/$(executable) \
			$(TARGET_DIR)/usr/bin/$(executable)$(sep))
	$(foreach script,cacao-session cacao-greeter,\
		$(INSTALL) -D -m 0755 $(STAGING_DIR)/usr/bin/$(script) \
			$(TARGET_DIR)/usr/bin/$(script)$(sep))
	$(foreach session,cacao cacao-sway,\
		$(INSTALL) -D -m 0644 \
			$(STAGING_DIR)/usr/share/wayland-sessions/$(session).desktop \
			$(TARGET_DIR)/usr/share/wayland-sessions/$(session).desktop$(sep))
	$(foreach service,org.freedesktop.impl.portal.desktop.cacao org.pureswift.Cacao.Settings,\
		$(INSTALL) -D -m 0644 \
			$(STAGING_DIR)/usr/share/dbus-1/services/$(service).service \
			$(TARGET_DIR)/usr/share/dbus-1/services/$(service).service$(sep))
	$(INSTALL) -D -m 0644 \
		$(STAGING_DIR)/usr/share/xdg-desktop-portal/portals/cacao.portal \
		$(TARGET_DIR)/usr/share/xdg-desktop-portal/portals/cacao.portal
	$(INSTALL) -D -m 0644 \
		$(STAGING_DIR)/usr/share/xdg-desktop-portal/cacao-portals.conf \
		$(TARGET_DIR)/usr/share/xdg-desktop-portal/cacao-portals.conf
	$(INSTALL) -D -m 0644 \
		$(STAGING_DIR)/usr/share/cacao/screen-capture.allow \
		$(TARGET_DIR)/usr/share/cacao/screen-capture.allow
	$(INSTALL) -D -m 0644 \
		$(STAGING_DIR)/usr/share/applications/org.pureswift.Cacao.Screenshot.desktop \
		$(TARGET_DIR)/usr/share/applications/org.pureswift.Cacao.Screenshot.desktop
	$(INSTALL) -D -m 0644 \
		$(STAGING_DIR)/usr/share/cacao/sway/config \
		$(TARGET_DIR)/usr/share/cacao/sway/config
	$(INSTALL) -D -m 0644 \
		$(STAGING_DIR)/etc/pam.d/cacao-lockscreen \
		$(TARGET_DIR)/etc/pam.d/cacao-lockscreen
endef

$(eval $(swift-cmake-package))
