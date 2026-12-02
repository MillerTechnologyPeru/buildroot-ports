################################################################################
#
# swift-coremodel-sqlite
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_COREMODEL_SQLITE_VERSION = 9d8f9f1e3063c8fff69ca96170608e5e333618ea
SWIFT_COREMODEL_SQLITE_SITE = $(call github,PureSwift,CoreModel-SQLite,$(SWIFT_COREMODEL_SQLITE_VERSION))
SWIFT_COREMODEL_SQLITE_LICENSE = MIT
SWIFT_COREMODEL_SQLITE_LICENSE_FILES = LICENSE
SWIFT_COREMODEL_SQLITE_DEPENDENCIES = swift-coremodel swift-sqlite

SWIFT_COREMODEL_SQLITE_LIBRARIES = CoreModelSQLite

$(eval $(swift-cmake-package))
