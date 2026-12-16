################################################################################
#
# sjeng
#
################################################################################

# Upstream has no releases; this is main.
SJENG_VERSION = 000019e7ec11cd18e99b2f1b7bc4e4486ed7c013
SJENG_SITE = $(call github,Swift-System-Packages,sjeng,$(SJENG_VERSION))
SJENG_LICENSE = GPL-2.0+
SJENG_LICENSE_FILES = LICENSE

SJENG_EXECUTABLES = sjeng

$(eval $(swift-cmake-package))
