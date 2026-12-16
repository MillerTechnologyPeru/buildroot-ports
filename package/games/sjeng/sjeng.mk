################################################################################
#
# sjeng
#
################################################################################

# Upstream has no releases; this is main.
SJENG_VERSION = 9a5c35ab0ceeaf4991180dfeeb07f19f81548e98
SJENG_SITE = $(call github,Swift-System-Packages,sjeng,$(SJENG_VERSION))
SJENG_LICENSE = GPL-2.0+
SJENG_LICENSE_FILES = LICENSE

SJENG_EXECUTABLES = sjeng

$(eval $(swift-cmake-package))
