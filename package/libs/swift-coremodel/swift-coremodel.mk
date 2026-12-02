################################################################################
#
# swift-coremodel
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_COREMODEL_VERSION = e94bc3abfd2b06df9c776fdc8166f68677993759
SWIFT_COREMODEL_SITE = $(call github,PureSwift,CoreModel,$(SWIFT_COREMODEL_VERSION))
SWIFT_COREMODEL_LICENSE = MIT
SWIFT_COREMODEL_LICENSE_FILES = LICENSE
SWIFT_COREMODEL_DEPENDENCIES = swift-foundation

# Without its macros, which need their compiler plugin.
SWIFT_COREMODEL_LIBRARIES = CoreModel

$(eval $(swift-cmake-package))
