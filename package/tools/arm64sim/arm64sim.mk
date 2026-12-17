################################################################################
#
# arm64sim
#
# Arm64Sim, x86Sim for arm64 Linux hosts: the simulator runtimes' arm64 code
# runs natively under Darling's aarch64 build, so there is no translator.
# Its Linux side, built from source and installed as x86sim's is (the
# install steps are x86sim.mk's): the launcher from this fork, with Darling
# and mtlvk from the x86sim-darling and x86sim-mtlvk packages, which build
# Arm64Sim's own pins on aarch64.
#
################################################################################

ARM64SIM_VERSION = d487b708bfce887e00dc0e0d236f9fdc7d124f01
ARM64SIM_SITE = $(call github,arm64sim,arm64sim,$(ARM64SIM_VERSION))
ARM64SIM_LICENSE = GPL-3.0+, MIT (tools/dev)
ARM64SIM_LICENSE_FILES = LICENSE NOTICE tools/dev/LICENSE

ARM64SIM_SUBDIR = tools/launcher
ARM64SIM_CARGO_BUILD_OPTS = --package x86sim-core --bin x86sim

# audiopus_sys builds its bundled libopus with CMake (the cmake crate).
ARM64SIM_DEPENDENCIES = \
	$(BR2_CMAKE_HOST_DEPENDENCY) host-python3 \
	x86sim-darling x86sim-mtlvk
ARM64SIM_CARGO_ENV = CMAKE=$(BR2_CMAKE)

# The fork's name for the same program, as its AppImage has it (the
# program and the data directory keep x86sim's names).
define ARM64SIM_INSTALL_TARGET_CMDS
	$(call X86SIM_INSTALL_PAYLOAD,ARM64SIM)
	ln -sf x86sim $(X86SIM_SHARE)/payload/tools/launcher/target/release/arm64sim
	ln -sf x86sim $(TARGET_DIR)/usr/bin/arm64sim
endef

$(eval $(cargo-package))
