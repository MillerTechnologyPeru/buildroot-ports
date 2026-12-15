################################################################################
#
# swift-aidl
#
################################################################################

SWIFT_AIDL_VERSION = 79735fd11383e02f2a24168560aa1d2675ddb395
SWIFT_AIDL_SITE = $(call github,PureSwift,swift-aidl,$(SWIFT_AIDL_VERSION))
SWIFT_AIDL_LICENSE = MIT
SWIFT_AIDL_LICENSE_FILES = LICENSE
SWIFT_AIDL_DEPENDENCIES = swift-binder

SWIFT_AIDL_LIBRARIES = AIDLCore AndroidFramework

ifeq ($(BR2_PACKAGE_SWIFT_AIDL_TOOL),y)
SWIFT_AIDL_DEPENDENCIES += swift-argument-parser
SWIFT_AIDL_CONF_OPTS += -DAIDL_BUILD_TOOL=ON
SWIFT_AIDL_EXECUTABLES = aidl-swift
else
SWIFT_AIDL_CONF_OPTS += -DAIDL_BUILD_TOOL=OFF
endif

$(eval $(swift-cmake-package))
