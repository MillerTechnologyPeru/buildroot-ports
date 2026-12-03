################################################################################
#
# inputplumber
#
################################################################################

INPUTPLUMBER_VERSION = 0.82.0
INPUTPLUMBER_SITE = $(call github,ShadowBlip,InputPlumber,v$(INPUTPLUMBER_VERSION))
INPUTPLUMBER_LICENSE = GPL-3.0+
INPUTPLUMBER_LICENSE_FILES = LICENSE
INPUTPLUMBER_DEPENDENCIES = host-clang host-pkgconf udev

# The udev and hidapi crates find libudev through pkg-config; uhidrs-sys
# generates its bindings to the kernel's uhid.h with bindgen, which loads
# libclang and reads the target's headers.
INPUTPLUMBER_CARGO_ENV = \
	PKG_CONFIG_ALLOW_CROSS=1 \
	LIBCLANG_PATH=$(HOST_DIR)/lib \
	BINDGEN_EXTRA_CLANG_ARGS="--sysroot=$(STAGING_DIR)"

INPUTPLUMBER_DATA = $(TARGET_DIR)/usr/share/inputplumber

# The daemon; the devices, profiles and capability maps it reads; its D-Bus
# policy; and the udev rules giving the session access to the controllers it
# drives. Not its systemd unit, autostart rule or hwdb, nor its D-Bus
# activation file, which is a placeholder upstream: S31inputplumber starts it.
# Upstream's RK3566 handhelds' devices and capability maps go beside its own.
define INPUTPLUMBER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 \
		$(@D)/target/$(RUSTC_TARGET_NAME)/release/inputplumber \
		$(TARGET_DIR)/usr/bin/inputplumber
	mkdir -p $(INPUTPLUMBER_DATA)
	cp -a $(@D)/rootfs/usr/share/inputplumber/. $(INPUTPLUMBER_DATA)/
	$(INSTALL) -m 0644 $(INPUTPLUMBER_PKGDIR)/devices/*.yaml \
		$(INPUTPLUMBER_DATA)/devices/
	$(INSTALL) -m 0644 $(INPUTPLUMBER_PKGDIR)/capability_maps/*.yaml \
		$(INPUTPLUMBER_DATA)/capability_maps/
	$(INSTALL) -D -m 0644 \
		$(@D)/rootfs/usr/share/dbus-1/system.d/org.shadowblip.InputPlumber.conf \
		$(TARGET_DIR)/usr/share/dbus-1/system.d/org.shadowblip.InputPlumber.conf
	for rule in 55-8bitdo-u2-controller.rules 60-inputplumber-uaccess.rules \
		99-inputplumber-device-setup.rules; do \
		$(INSTALL) -D -m 0644 $(@D)/rootfs/usr/lib/udev/rules.d/$$rule \
			$(TARGET_DIR)/usr/lib/udev/rules.d/$$rule || exit 1; \
	done
endef

define INPUTPLUMBER_INSTALL_INIT_SYSV
	$(INSTALL) -D -m 0755 $(INPUTPLUMBER_PKGDIR)/files/S31inputplumber \
		$(TARGET_DIR)/etc/init.d/S31inputplumber
endef

$(eval $(cargo-package))
