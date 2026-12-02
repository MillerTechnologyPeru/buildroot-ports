################################################################################
#
# swift-sqlite
#
################################################################################

# Upstream's releases predate its CMake build; this is master.
SWIFT_SQLITE_VERSION = 2b92ab9b1f10dccb8e72377b4833faddb77c9f82
SWIFT_SQLITE_SITE = $(call github,PureSwift,SQLite,$(SWIFT_SQLITE_VERSION))
SWIFT_SQLITE_LICENSE = MIT
SWIFT_SQLITE_LICENSE_FILES = LICENSE
SWIFT_SQLITE_DEPENDENCIES = swift-foundation sqlite

# Over the system's SQLite, never SQLCipher.
SWIFT_SQLITE_LIBRARIES = SQLite

# SQLite is built without library evolution, so whatever imports it imports
# CSQLite as well; the project installs it in the resource directory.
SWIFT_SQLITE_C_MODULES = CSQLite

$(eval $(swift-cmake-package))
