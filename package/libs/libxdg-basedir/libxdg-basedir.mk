################################################################################
#
# libxdg-basedir
#
################################################################################

LIBXDG_BASEDIR_VERSION = 1.2.3
LIBXDG_BASEDIR_SITE = $(call github,devnev,libxdg-basedir,libxdg-basedir-$(LIBXDG_BASEDIR_VERSION))
LIBXDG_BASEDIR_LICENSE = MIT
LIBXDG_BASEDIR_LICENSE_FILES = COPYING
LIBXDG_BASEDIR_INSTALL_STAGING = YES
# The tag's archive has only configure.ac.
LIBXDG_BASEDIR_AUTORECONF = YES

# AC_FUNC_MALLOC and AC_FUNC_REALLOC cannot run their test programs when
# cross-compiling, so they assume the worst and rename malloc and realloc
# to rpl_malloc and rpl_realloc, which nothing defines.
LIBXDG_BASEDIR_CONF_ENV = \
	ac_cv_func_malloc_0_nonnull=yes \
	ac_cv_func_realloc_0_nonnull=yes
LIBXDG_BASEDIR_CONF_OPTS = --disable-doxygen-doc

$(eval $(autotools-package))
