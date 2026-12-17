################################################################################
#
# x86sim-arm64jit
#
# x86Sim's arm64 translator, for x86_64 only: the simulator runtimes are
# arm64 code. libarm64jit.so (linux/arm64jit, over dynarmic) and its
# a64hugecopy helper are Linux programs; arm64host, the small x86_64 Mach-O
# program Darling's mldr runs arm64-only Mach-Os through, is built against
# Darling's own SDK with the ld64 of Darling's build, nothing from Apple, as
# the forks' release build does (build/release/build.sh, arm64jit and
# arm64host steps). All three go where linux/arm64jit/install.sh puts them,
# next to Darling's mldr.
#
################################################################################

X86SIM_ARM64JIT_VERSION = fbbcafdfb34eb3a899e56f26e0f2039524281429
X86SIM_ARM64JIT_SITE = $(call github,x86sim,x86sim,$(X86SIM_ARM64JIT_VERSION))
X86SIM_ARM64JIT_SOURCE = x86sim-$(X86SIM_ARM64JIT_VERSION).tar.gz
X86SIM_ARM64JIT_LICENSE = GPL-3.0+, 0BSD (dynarmic), Apache-2.0 (astcenc), BSD-3-Clause (lzfse)
X86SIM_ARM64JIT_LICENSE_FILES = \
	LICENSE \
	external/dynarmic/LICENSE.txt \
	linux/arm64jit/third_party/astcenc/LICENSE.txt \
	linux/arm64jit/third_party/lzfse/LICENSE
X86SIM_ARM64JIT_DEPENDENCIES = boost host-clang x86sim-darling

X86SIM_ARM64JIT_SUBDIR = linux/arm64jit
X86SIM_ARM64JIT_SUPPORTS_IN_SOURCE_BUILD = NO

# external/dynarmic at the commit the superproject records, and the
# submodules of dynarmic its x86_64 build reads, as <path>:<GitHub
# owner/repo>:<commit> (build/submodules.sh leaves out catch, biscuit,
# oaknut and zydis's own zycore: no x86_64 build without tests reads them).
X86SIM_ARM64JIT_SUBMODULES = \
	external/dynarmic:x86sim/dynarmic:79dd6767a35fabb0450a9f8e7260c301730ea0e6 \
	external/dynarmic/externals/fmt:fmtlib/fmt:7b273fbb541c7c9058800bc613f4291274b2d26e \
	external/dynarmic/externals/mcl:azahar-emu/mcl:5fc4beaf331037649b10625736b41365defb4f50 \
	external/dynarmic/externals/robin-map:Tessil/robin-map:054ec5ad67440fcd65e0497e5a27ef31f53fcc7f \
	external/dynarmic/externals/xbyak:herumi/xbyak:8c0098b69f95d02dea47efcdd42ab5aa2d03c72d \
	external/dynarmic/externals/zycore:zyantific/zycore-c:0b2432ced0884fd152b471d97ecf0258ff4d859f \
	external/dynarmic/externals/zydis:zyantific/zydis:bffbb610cfea643b98e87658b9058382f7522807

x86sim-arm64jit-field = $(word $(2),$(subst :, ,$(1)))
x86sim-arm64jit-tarball = \
	$(lastword $(subst /, ,$(call x86sim-arm64jit-field,$(1),2)))-$(call x86sim-arm64jit-field,$(1),3).tar.gz

X86SIM_ARM64JIT_EXTRA_DOWNLOADS = \
	$(foreach s,$(X86SIM_ARM64JIT_SUBMODULES),\
		https://github.com/$(call x86sim-arm64jit-field,$(s),2)/archive/$(call x86sim-arm64jit-field,$(s),3)/$(call x86sim-arm64jit-tarball,$(s)))

define X86SIM_ARM64JIT_UNPACK_SUBMODULES
	$(foreach s,$(X86SIM_ARM64JIT_SUBMODULES),
		mkdir -p $(@D)/$(call x86sim-arm64jit-field,$(s),1)
		$(TAR) -xzf $(X86SIM_ARM64JIT_DL_DIR)/$(call x86sim-arm64jit-tarball,$(s)) \
			--strip-components=1 -C $(@D)/$(call x86sim-arm64jit-field,$(s),1)
	)
endef
X86SIM_ARM64JIT_POST_EXTRACT_HOOKS += X86SIM_ARM64JIT_UNPACK_SUBMODULES

# dynarmic and the libraries it bundles are linked into libarm64jit.so
# statically, as upstream builds them. Built with Buildroot's GCC: the
# ThinLTO upstream adds with Clang and lld is a speed-up, which GCC goes
# without.
X86SIM_ARM64JIT_CONF_OPTS = \
	-DCMAKE_BUILD_TYPE=Release \
	-DBUILD_SHARED_LIBS=OFF

X86SIM_ARM64JIT_BUILD_OPTS = --target arm64jit a64hugecopy

X86SIM_ARM64JIT_ARM64HOST = $(@D)/host/arm64host/arm64host

# host/arm64host/build.sh finds Darling's sources from its build directory's
# CMakeCache.txt, and runs "clang" (Buildroot's host Clang, first in PATH).
define X86SIM_ARM64JIT_BUILD_ARM64HOST
	PATH=$(BR_PATH) ARM64HOST_OUT=$(X86SIM_ARM64JIT_ARM64HOST) \
		$(@D)/host/arm64host/build.sh $(X86SIM_DARLING_BUILDDIR)
endef
X86SIM_ARM64JIT_POST_BUILD_HOOKS += X86SIM_ARM64JIT_BUILD_ARM64HOST

# The launcher reads the translator's code-generation version from
# libarm64jit.so's g_build symbol, so the release strips only its debug
# information. Buildroot's strip (BR2_STRIP_strip) takes the symbol table
# too, unless libarm64jit.so is in BR2_STRIP_EXCLUDE_FILES; the launcher
# then reads the version from linux/arm64jit/jitcache.cpp in its payload.
X86SIM_ARM64JIT_LIBEXEC = $(TARGET_DIR)/opt/x86sim/darling/libexec/darling/usr/libexec/darling

define X86SIM_ARM64JIT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(X86SIM_ARM64JIT_BUILDDIR)/libarm64jit.so \
		$(X86SIM_ARM64JIT_LIBEXEC)/libarm64jit.so
	$(INSTALL) -D -m 0755 $(X86SIM_ARM64JIT_BUILDDIR)/a64hugecopy \
		$(X86SIM_ARM64JIT_LIBEXEC)/a64hugecopy
	$(INSTALL) -D -m 0755 $(X86SIM_ARM64JIT_ARM64HOST) \
		$(X86SIM_ARM64JIT_LIBEXEC)/arm64host
endef

$(eval $(cmake-package))
