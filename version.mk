# Cellframe Node Diagtool Version Configuration
# This file defines the version for the entire project

# Version components
VERSION_MAJOR = 1
VERSION_MINOR = 0
VERSION_PATCH = 2

# Build metadata (can be overridden by CI)
VERSION_BUILD = 

# Full version string
VERSION = $(VERSION_MAJOR).$(VERSION_MINOR).$(VERSION_PATCH)$(if $(VERSION_BUILD),-$(VERSION_BUILD),)

# Export variables for use in other makefiles and scripts
export VERSION_MAJOR VERSION_MINOR VERSION_PATCH VERSION_BUILD VERSION
