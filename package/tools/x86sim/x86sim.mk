################################################################################
#
# x86sim
#
# x86Sim runs Apple's iOS Simulator runtime on Linux: Darling for the macOS
# side, an arm64 translator, Metal on Vulkan. This is its Linux side, built
# from source, laid out as the forks' AppImage lays itself out
# (build/release/appimage.sh), so that the same entry script (AppRun) and the
# same program find everything where they expect it:
#
#   /usr/bin/x86sim              AppRun: copies the payload into
#                                ~/.local/share/x86sim and runs the program
#   /usr/share/x86sim/payload    cli, linux, tools/debug and tools/dev from
#                                the source, with the built
#                                launcher (tools/launcher/target/release/x86sim)
#                                and mtlvk (x86sim-mtlvk)
#   /usr/share/x86sim/darling    the Darling it ships, here a link to
#                                /opt/x86sim/darling (x86sim-darling)
#
# The superproject's host and tests/arm64 directories hold Mach-O programs
# it commits already built, with Apple's SDK: the simulator-side helpers and
# the arm64 test programs. Only what is built from source is installed, so
# they are left out, and the simulator side has to be provided on the device
# (see Config.in). Nothing from Apple is downloaded or built: the simulator
# runtimes, ipsw and 7-Zip are fetched or provided on the device too.
#
# This file also holds the install steps Arm64Sim shares (arm64sim.mk).
#
################################################################################

X86SIM_VERSION = fbbcafdfb34eb3a899e56f26e0f2039524281429
X86SIM_SITE = $(call github,x86sim,x86sim,$(X86SIM_VERSION))
X86SIM_LICENSE = GPL-3.0+, MIT (tools/dev)
X86SIM_LICENSE_FILES = LICENSE NOTICE tools/dev/LICENSE

# The one program, x86sim (the commands, the hub, ctl, aot, mcp, dev), from
# the launcher workspace. The hub's page is committed prebuilt
# (core/src/share/dist), so no WebAssembly is built.
X86SIM_SUBDIR = tools/launcher
X86SIM_CARGO_BUILD_OPTS = --package x86sim-core --bin x86sim

# audiopus_sys builds its bundled libopus with CMake (the cmake crate).
# openh264-sys2 assembles OpenH264's x86_64 code with nasm when it finds
# one and quietly goes without otherwise: host-nasm, so the result does not
# depend on the build machine.
X86SIM_DEPENDENCIES = \
	$(BR2_CMAKE_HOST_DEPENDENCY) host-nasm host-python3 \
	x86sim-arm64jit x86sim-darling x86sim-mtlvk
X86SIM_CARGO_ENV = CMAKE=$(BR2_CMAKE)

X86SIM_SHARE = $(TARGET_DIR)/usr/share/x86sim
X86SIM_OPT_DARLING = $(TARGET_DIR)/opt/x86sim/darling

# The payload, Darling's finishing touches and AppRun, for x86sim and
# arm64sim alike; $(1) is the package's variable prefix (X86SIM, ARM64SIM).
#
# - The payload is the source's own files, as the AppImage takes them with
#   git ls-files (mtlvk's sources and the dsc-builder dropped as there).
# - VERSION names the payload's copy in the data directory; the commit is
#   no release version, so the program never offers itself an update.
# - Darling: the directories and the libkqueue_sim platform fix the forks'
#   release build adds after installing Darling (build/release/build.sh).
# - DARLING_ID is computed as appimage.sh computes it; AppRun runs Darling
#   from /opt/x86sim/darling ("system" mode) when the .x86sim-complete there
#   matches it and bin/darling is setuid.
# - AppRun takes its files from beside itself; here they are in
#   /usr/share/x86sim, which is the one line changed.
define X86SIM_INSTALL_PAYLOAD
	mkdir -p $(X86SIM_SHARE)/payload $(X86SIM_SHARE)/bin $(X86SIM_SHARE)/licenses
	cd $(@D) && cp -a --parents \
		cli linux tools/debug tools/dev \
		docs/RELEASE.md README.md LICENSE \
		$(X86SIM_SHARE)/payload/
	rm -rf $(X86SIM_SHARE)/payload/linux/mtlvk/src \
		$(X86SIM_SHARE)/payload/linux/dsc-builder
	$(INSTALL) -D -m 0755 \
		$(@D)/tools/launcher/target/$(RUSTC_TARGET_NAME)/$(if $(BR2_ENABLE_DEBUG),debug,release)/x86sim \
		$(X86SIM_SHARE)/payload/tools/launcher/target/release/x86sim
	echo $($(1)_VERSION) > $(X86SIM_SHARE)/VERSION
	$(INSTALL) -m 0644 $(@D)/LICENSE $(X86SIM_SHARE)/licenses/x86sim-LICENSE
	$(INSTALL) -m 0644 $(@D)/tools/dev/LICENSE \
		$(X86SIM_SHARE)/licenses/omarchy-apple-dev-LICENSE
	$(INSTALL) -m 0644 $(@D)/NOTICE $(X86SIM_SHARE)/NOTICE
	mkdir -p $(X86SIM_OPT_DARLING)/libexec/darling/private/var/tmp \
		$(X86SIM_OPT_DARLING)/libexec/darling/private/var/log
	chmod 1777 $(X86SIM_OPT_DARLING)/libexec/darling/private/var/tmp
	$(HOST_DIR)/bin/python3 -I $(@D)/tools/debug/set_macho_platform.py \
		$(X86SIM_OPT_DARLING)/libexec/darling/usr/lib/darling/libkqueue_sim.dylib >/dev/null
	rm -f $(X86SIM_OPT_DARLING)/.x86sim-complete
	cd $(X86SIM_OPT_DARLING) && \
		find . -type f -o -type l | LC_ALL=C sort | while read -r f; do \
			if [ -L "$$f" ]; then echo "$$f -> $$(readlink "$$f")"; \
			else echo "$$f $$(stat -c %a "$$f") $$(sha256sum < "$$f" | cut -c1-16)"; fi; \
		done | sha256sum | cut -c1-16 > $(X86SIM_SHARE)/DARLING_ID
	cp $(X86SIM_SHARE)/DARLING_ID $(X86SIM_OPT_DARLING)/.x86sim-complete
	ln -sfn /opt/x86sim/darling $(X86SIM_SHARE)/darling
	$(INSTALL) -m 0755 $(@D)/build/release/install-helper.sh \
		$(@D)/build/release/darling-userns.sh \
		$(@D)/build/release/darling-nonroot.sh \
		$(X86SIM_SHARE)/
	grep -qx 'S=$$HERE/usr/share/x86sim' $(@D)/build/release/AppRun
	sed 's|^S=$$HERE/usr/share/x86sim$$|S=/usr/share/x86sim|' \
		$(@D)/build/release/AppRun > $(@D)/build/release/AppRun.buildroot
	$(INSTALL) -D -m 0755 $(@D)/build/release/AppRun.buildroot \
		$(TARGET_DIR)/usr/bin/x86sim
	$(INSTALL) -D -m 0644 $(@D)/build/release/x86sim.desktop \
		$(TARGET_DIR)/usr/share/applications/x86sim.desktop
	$(INSTALL) -D -m 0644 $(@D)/build/release/x86sim.png \
		$(TARGET_DIR)/usr/share/icons/hicolor/256x256/apps/x86sim.png
endef

define X86SIM_INSTALL_TARGET_CMDS
	$(call X86SIM_INSTALL_PAYLOAD,X86SIM)
endef

$(eval $(cargo-package))
