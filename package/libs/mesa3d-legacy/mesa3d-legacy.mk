################################################################################
#
# mesa3d-legacy
#
# Mesa 21.3.9, the last release with the classic DRI drivers, for the ATI
# Radeons current Mesa dropped (r100, r200), in place of Buildroot's mesa3d.
# The amber branch, which continued 21.3 for those drivers, has only CI and
# documentation changes after 21.3.9 that matter here, so the release
# tarball is used.
#
################################################################################

MESA3D_LEGACY_VERSION = 21.3.9
MESA3D_LEGACY_SOURCE = mesa-$(MESA3D_LEGACY_VERSION).tar.xz
MESA3D_LEGACY_SITE = https://archive.mesa3d.org/older-versions/21.x
MESA3D_LEGACY_LICENSE = MIT, SGI, Khronos
MESA3D_LEGACY_LICENSE_FILES = docs/license.rst
MESA3D_LEGACY_INSTALL_STAGING = YES
MESA3D_LEGACY_PROVIDES = libgl libegl libgles libgbm

MESA3D_LEGACY_DEPENDENCIES = \
	host-bison \
	host-flex \
	host-python-mako \
	expat \
	libdrm \
	zlib \
	xlib_libX11 \
	xlib_libXdamage \
	xlib_libXext \
	xlib_libXfixes \
	xlib_libXrandr \
	xlib_libxshmfence \
	xlib_libXxf86vm \
	libxcb

# r100 and r200: the classic drivers this package exists for. r300 and
# softpipe: Gallium's, so the same image runs on the r300 family and has a
# software fallback. -Damber is not set: it would build the classic drivers
# alone, without the Gallium ones.
MESA3D_LEGACY_CONF_OPTS = \
	-Ddri-drivers=r100,r200 \
	-Dgallium-drivers=r300,swrast \
	-Dvulkan-drivers= \
	-Dglx=dri \
	-Ddri3=enabled \
	-Degl=enabled \
	-Dgbm=enabled \
	-Dgles1=disabled \
	-Dgles2=enabled \
	-Dshared-glapi=enabled \
	-Dglvnd=false \
	-Dllvm=disabled \
	-Dshared-llvm=disabled \
	-Ddraw-use-llvm=false \
	-Dgallium-vdpau=disabled \
	-Dgallium-xvmc=disabled \
	-Dgallium-omx=disabled \
	-Dgallium-va=disabled \
	-Dgallium-xa=disabled \
	-Dgallium-nine=false \
	-Dgallium-opencl=disabled \
	-Dmicrosoft-clc=disabled \
	-Dvalgrind=disabled \
	-Dlibunwind=disabled \
	-Dlmsensors=disabled \
	-Dzstd=disabled \
	-Dselinux=false \
	-Dosmesa=false \
	-Dbuild-tests=false \
	-Dperfetto=false \
	-Dpower8=disabled

ifeq ($(BR2_PACKAGE_WAYLAND),y)
MESA3D_LEGACY_DEPENDENCIES += host-wayland wayland wayland-protocols
MESA3D_LEGACY_CONF_OPTS += -Dplatforms=x11,wayland
else
MESA3D_LEGACY_CONF_OPTS += -Dplatforms=x11
endif

# Code from 2021 against GCC 15:
# - GCC 14 made these warnings errors, and Mesa 21.3 trips them.
# - GCC 13's libstdc++ stopped including <cstdint> from the headers Mesa's
#   C++ relies on for it.
# The C standard is Mesa's own (c11), so GCC 15's C23 default does not apply.
MESA3D_LEGACY_CFLAGS = $(TARGET_CFLAGS) \
	-Wno-error=incompatible-pointer-types \
	-Wno-error=implicit-function-declaration \
	-Wno-error=int-conversion
MESA3D_LEGACY_CXXFLAGS = $(TARGET_CXXFLAGS) -include cstdint

$(eval $(meson-package))
