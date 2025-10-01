#!/bin/bash

# Script to extract version from version.mk
# Usage: ./scripts/get-version.sh [--major|--minor|--patch|--build|--full]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
VERSION_FILE="$PROJECT_ROOT/version.mk"

if [ ! -f "$VERSION_FILE" ]; then
    echo "Error: version.mk not found at $VERSION_FILE" >&2
    exit 1
fi

# Source the version.mk file (convert make syntax to bash)
eval $(grep -E "^VERSION_" "$VERSION_FILE" | sed 's/ = /=/')

# Handle build metadata
# Only add build metadata in development mode or if explicitly requested
if [ "$INCLUDE_BUILD_METADATA" = "true" ]; then
    if [ -n "$CI_COMMIT_SHORT_SHA" ]; then
        VERSION_BUILD="$CI_COMMIT_SHORT_SHA"
    elif [ -n "$VERSION_BUILD" ]; then
        # Use existing build metadata
        :
    else
        # Generate build metadata from git if available
        if command -v git >/dev/null 2>&1 && [ -d "$PROJECT_ROOT/.git" ]; then
            VERSION_BUILD=$(git rev-parse --short HEAD 2>/dev/null || echo "dev")
        else
            VERSION_BUILD="dev"
        fi
    fi
else
    # Production mode: no build metadata
    VERSION_BUILD=""
fi

# Construct full version
if [ -n "$VERSION_BUILD" ]; then
    FULL_VERSION="${VERSION_MAJOR}.${VERSION_MINOR}.${VERSION_PATCH}-${VERSION_BUILD}"
else
    FULL_VERSION="${VERSION_MAJOR}.${VERSION_MINOR}.${VERSION_PATCH}"
fi

# Handle command line arguments
case "${1:-}" in
    --major)
        echo "$VERSION_MAJOR"
        ;;
    --minor)
        echo "$VERSION_MINOR"
        ;;
    --patch)
        echo "$VERSION_PATCH"
        ;;
    --build)
        echo "$VERSION_BUILD"
        ;;
    --full|"")
        echo "$FULL_VERSION"
        ;;
    *)
        echo "Usage: $0 [--major|--minor|--patch|--build|--full]" >&2
        exit 1
        ;;
esac
