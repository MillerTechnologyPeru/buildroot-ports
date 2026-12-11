################################################################################
#
# python-pygame2
#
# pygame-ce, the community edition of pygame 2 on SDL2. It installs the same
# "pygame" module, so PortMaster's Python ports and other pygame programs run
# unchanged. Upstream pygame has had no release since 2.6.1 (2024), which no
# longer compiles against Python 3.15: it still calls PyWeakref_GetObject,
# removed in 3.15.
#
# pygame-ce builds with Meson (meson-python for wheels), so this is a meson
# package, set up the way Buildroot's numpy is: the python module meson
# loads runs the host interpreter, and _PYTHON_SYSCONFIGDATA_NAME with
# PYTHONPATH make it report the target's include and site-packages paths.
# "stripped" leaves out the docs, tests, examples and type stubs, which
# would otherwise need Sphinx at build time.
#
################################################################################

PYTHON_PYGAME2_VERSION = 2.5.8
PYTHON_PYGAME2_SITE = $(call github,pygame-community,pygame-ce,$(PYTHON_PYGAME2_VERSION))
PYTHON_PYGAME2_LICENSE = LGPL-2.1+
PYTHON_PYGAME2_LICENSE_FILES = docs/LGPL.txt
PYTHON_PYGAME2_DEPENDENCIES = host-pkgconf host-python-cython python3 \
	sdl2 sdl2_image sdl2_mixer sdl2_ttf freetype

PYTHON_PYGAME2_CONF_ENV = \
	_PYTHON_SYSCONFIGDATA_NAME=$(PKG_PYTHON_SYSCONFIGDATA_NAME) \
	PYTHONPATH="$(PYTHON3_PATH)"
PYTHON_PYGAME2_NINJA_ENV = \
	_PYTHON_SYSCONFIGDATA_NAME=$(PKG_PYTHON_SYSCONFIGDATA_NAME) \
	PYTHONPATH="$(PYTHON3_PATH)"

# pygame.midi needs portmidi, which nothing here packages.
PYTHON_PYGAME2_CONF_OPTS = \
	-Dstripped=true \
	-Dmidi=disabled \
	-Dsdl_api=2 \
	-Derror_on_warns=false \
	-Derror_docs_missing=false

$(eval $(meson-package))
