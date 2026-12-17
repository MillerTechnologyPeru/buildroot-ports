################################################################################
#
# x86sim-mtlvk
#
# mtlvk, the Linux side of x86Sim's Metal stand-in: simulator programs' Metal
# calls arrive over its protocol and run on Vulkan through metal2vulkan's
# runtime. It lives in the superproject (linux/mtlvk) and takes metal2vulkan
# by path from the external/metal2vulkan submodule. x86Sim's on x86_64,
# Arm64Sim's on aarch64; the two forks' mtlvk share one Cargo.lock.
#
# Not a cargo-package: Buildroot vendors a crate's dependencies from the main
# archive alone, and mtlvk's path dependencies are in another one (the
# submodule, which GitHub's archive of the superproject leaves out). So the
# crates its Cargo.lock names are downloaded one by one from crates.io, at
# the versions and checksums the lock file records, and vendored here.
#
################################################################################

ifeq ($(BR2_aarch64),y)
X86SIM_MTLVK_VERSION = d487b708bfce887e00dc0e0d236f9fdc7d124f01
X86SIM_MTLVK_SITE = $(call github,arm64sim,arm64sim,$(X86SIM_MTLVK_VERSION))
X86SIM_MTLVK_SOURCE = arm64sim-$(X86SIM_MTLVK_VERSION).tar.gz
X86SIM_MTLVK_METAL2VULKAN = 0202d33c69822429e8a249cc6ff04270309cca0c
else
X86SIM_MTLVK_VERSION = 1f879bc836edc9d990ee8bbaa26e8640655a7ba2
X86SIM_MTLVK_SITE = $(call github,x86sim,x86sim,$(X86SIM_MTLVK_VERSION))
X86SIM_MTLVK_SOURCE = x86sim-$(X86SIM_MTLVK_VERSION).tar.gz
X86SIM_MTLVK_METAL2VULKAN = 804901d007ca9bf4bcad410ac0bb8239334fbcae
endif
# mtlvk's own manifest: GPL-2.0-or-later OR LGPL-3.0-or-later, as
# metal2vulkan's; the superproject's LICENSE is the GPL-3.0 it is under too.
X86SIM_MTLVK_LICENSE = GPL-2.0+ or LGPL-3.0+
X86SIM_MTLVK_LICENSE_FILES = \
	LICENSE \
	external/metal2vulkan/LICENSE \
	external/metal2vulkan/LICENSE-GPL-2.0 \
	external/metal2vulkan/LICENSE-LGPL-3.0
X86SIM_MTLVK_DEPENDENCIES = host-rustc

# metal2vulkan, at the commit the superproject records (x86sim/metal2vulkan,
# which both forks use).
X86SIM_MTLVK_METAL2VULKAN_SOURCE = metal2vulkan-$(X86SIM_MTLVK_METAL2VULKAN).tar.gz
X86SIM_MTLVK_EXTRA_DOWNLOADS = \
	https://github.com/x86sim/metal2vulkan/archive/$(X86SIM_MTLVK_METAL2VULKAN)/$(X86SIM_MTLVK_METAL2VULKAN_SOURCE)

# linux/mtlvk/Cargo.lock, every registry package in it as
# <name>:<version>:<sha256>; the hash file has the same checksums. Windows
# crates included: Cargo resolves the whole lock file, whatever the target.
X86SIM_MTLVK_CRATES = \
	ash:0.38.0+1.3.281:0bb44936d800fea8f016d7f2311c6a4f97aebd5dc86f09906139ec848cf3a46f \
	block-buffer:0.12.1:d2f6c7dbe95a6ed67ad9f18e57daf93a2f034c524b99fd2b76d18fdfeb6660aa \
	cfg-if:1.0.5:4e7648175b45a9a48536d676f68d918270699102aa8dab5496df06904c914600 \
	cpufeatures:0.3.1:5ca28b0ae3115b884660db4118d803791fd6756b6e88f39c0f3f7859060d7566 \
	crypto-common:0.2.2:ce6e4c961d6cd6c9a86db418387425e8bdeaf05b3c8bc1411e6dca4c252f1453 \
	digest:0.11.3:f1dd6dbb5841937940781866fa1281a1ff7bd3bf827091440879f9994983d5c2 \
	hybrid-array:0.4.15:27f864f10dfb56725ce5ce5472bc52252c8f93a4ab86327122cebf62c5f59a17 \
	itoa:1.0.18:8f42a60cbdf9a97f5d2305f08a87dc4e09308d1276d28c869c684d7777685682 \
	libc:0.2.191:65cd87c9a6d60536580b316ad985726104730a5151c99845f2490428ef91240a \
	libloading:0.8.9:d7c4b02199fee7c5d21a5ae7d8cfa79a6ef5bb2fc834d6e9058e89c825efdc55 \
	memchr:2.8.3:cf8baf1c55e62ffcace7a9f06f4bd9cd3f0c4beb022d3b367256b91b87513d98 \
	proc-macro2:1.0.107:985e7ec9bb745e6ce6535b544d84d6cd6f7ad8bd711c398938ae983b91a766d9 \
	quote:1.0.47:1fbf4db142a473a8d80c26bbf18454ed458bf8d26c8219c331daecfdbd079001 \
	serde:1.0.229:4148590afebada386688f18773da617792bf2ef03ffc1e4cbd2b1d45b023e0ba \
	serde_core:1.0.229:67dca2c9c51e58a4791a4b1ed58308b39c64224d349a935ab5039aa360942a48 \
	serde_derive:1.0.229:e7a5d71263a5a7d47b41f6b3f06ba276f10cc18b0931f1799f710578e2309348 \
	serde_json:1.0.154:e7e9cc8b1b85264074fbcc02a88680c4096b1e47df8f739dceb03bf482f04bd6 \
	sha2:0.11.1:47d7069beb7d6ac7b9acd1039986e73443f24234f41074da099d6f994ac9ad19 \
	syn:3.0.9:d78c8dee4c7bf0e14673097256fed6142ce9d3b85a408189d07482442145823b \
	typenum:1.20.1:b6f5e870be6c3b371b77fe0ee0bafb859fa4964b4404c27de1d380043c4dda20 \
	unicode-ident:1.0.27:a2c754d6c33795a1c324727428e5a7dedb5b06195f9890bdbcba760d3e246563 \
	windows-link:0.2.1:f0805222e57f7521d6a62e36fa9163bc891acd422f971defe97d64e70d0a4fe5 \
	windows-sys:0.61.2:ae137229bcbd6cdf0f7b80a31df61766145077ddf49416a728b02cb3921ff3fc \
	zmij:1.0.23:29666d0abbfad1e3dc4dcf6144730dd3a3ab225bbbdac83319345b1b44ccfc1b

x86sim-mtlvk-crate-field = $(word $(2),$(subst :, ,$(1)))
x86sim-mtlvk-crate = $(call x86sim-mtlvk-crate-field,$(1),1)-$(call x86sim-mtlvk-crate-field,$(1),2)

X86SIM_MTLVK_EXTRA_DOWNLOADS += \
	$(foreach c,$(X86SIM_MTLVK_CRATES),\
		https://static.crates.io/crates/$(call x86sim-mtlvk-crate-field,$(c),1)/$(call x86sim-mtlvk-crate,$(c)).crate)

# A vendored directory source as "cargo vendor" makes one: each crate
# unpacked, with a .cargo-checksum.json that gives the package's checksum
# (Cargo checks it against the lock file) and no per-file list.
X86SIM_MTLVK_VENDOR = $(@D)/linux/mtlvk/VENDOR

define X86SIM_MTLVK_UNPACK_DEPENDENCIES
	mkdir -p $(@D)/external/metal2vulkan
	$(TAR) -xzf $(X86SIM_MTLVK_DL_DIR)/$(X86SIM_MTLVK_METAL2VULKAN_SOURCE) \
		--strip-components=1 -C $(@D)/external/metal2vulkan
	mkdir -p $(X86SIM_MTLVK_VENDOR)
	$(foreach c,$(X86SIM_MTLVK_CRATES),
		$(TAR) -xzf $(X86SIM_MTLVK_DL_DIR)/$(call x86sim-mtlvk-crate,$(c)).crate \
			-C $(X86SIM_MTLVK_VENDOR)
		printf '{"files":{},"package":"%s"}\n' $(call x86sim-mtlvk-crate-field,$(c),3) \
			> $(X86SIM_MTLVK_VENDOR)/$(call x86sim-mtlvk-crate,$(c))/.cargo-checksum.json
	)
	mkdir -p $(@D)/linux/mtlvk/.cargo
	printf '[source.crates-io]\nreplace-with = "vendored-sources"\n\n[source.vendored-sources]\ndirectory = "VENDOR"\n' \
		> $(@D)/linux/mtlvk/.cargo/config.toml
endef
X86SIM_MTLVK_POST_EXTRACT_HOOKS += X86SIM_MTLVK_UNPACK_DEPENDENCIES

define X86SIM_MTLVK_BUILD_CMDS
	cd $(@D)/linux/mtlvk && \
	$(TARGET_MAKE_ENV) \
		$(TARGET_CONFIGURE_OPTS) \
		$(PKG_CARGO_ENV) \
		cargo build \
			--offline \
			--locked \
			$(if $(BR2_ENABLE_DEBUG),,--release) \
			--manifest-path Cargo.toml
endef

# Where the forks' release puts it in the payload (linux/mtlvk/target/
# release/mtlvk; X86SIM_MTLVK's default), see x86sim.mk.
define X86SIM_MTLVK_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 \
		$(@D)/linux/mtlvk/target/$(RUSTC_TARGET_NAME)/$(if $(BR2_ENABLE_DEBUG),debug,release)/mtlvk \
		$(TARGET_DIR)/usr/share/x86sim/payload/linux/mtlvk/target/release/mtlvk
endef

$(eval $(generic-package))
