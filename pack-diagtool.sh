#!/bin/bash -e

# Standalone packaging script for Cellframe Diagtool
set -e

if [ ${0:0:1} = "/" ]; then
	HERE=`dirname $0`
else
	CMD=`pwd`/$0
	HERE=`dirname ${CMD}`
fi

Help()
{
   echo "cellframe-diagtool pack"
   echo "Usage: pack-diagtool.sh [debug|release|rwd] [OPTIONS]"
   echo "--sign PATH should provide a path to file with env variables"
}

POSITIONAL_ARGS=()

while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help)
      Help
      exit 0
      ;;
    -t|--target)
      TARGET="$2"
      shift # past argument
      shift # past value
      ;;
    --target)
      if [[ "$2" != "" && "$2" != -* ]]; then
        TARGET="$2"
        shift # past value
      fi
      shift # past argument
      ;;
    -s|--sign)
      SIGNCONFIG="$2"
      shift # past argument
      shift # past value
      ;;
    *)
      POSITIONAL_ARGS+=("$1") # save positional arg
      shift # past argument
      ;;
  esac
done

set -- "${POSITIONAL_ARGS[@]}" # restore positional parameters

BUILD_TYPE="${1:-release}"
BUILD_OPTIONS="${@:2}"

BUILD_TARGET="${TARGET:-linux}"

# Validate build type
case "${BUILD_TYPE}" in
    debug|release|rwd)
        ;;
    *)
        echo "Invalid build type: ${BUILD_TYPE}"
        echo "Valid types: debug, release, rwd"
        exit 1
        ;;
esac

# Validate target
case "${BUILD_TARGET}" in
    linux|osx|windows)
        ;;
    *)
        echo "Invalid target: ${BUILD_TARGET}"
        echo "Valid targets: linux, osx, windows"
        exit 1
        ;;
esac

DIST_DIR=${HERE}/../build_diagtool_${BUILD_TARGET}_${BUILD_TYPE}/dist
BUILD_DIR=${HERE}/../build_diagtool_${BUILD_TARGET}_${BUILD_TYPE}/build
OUT_DIR=${HERE}/../build_diagtool_${BUILD_TARGET}_${BUILD_TYPE}/

# Check if build exists
[ ! -d ${BUILD_DIR} ] && { echo "No build found: $BUILD_TARGET/$BUILD_TYPE. Run build-diagtool.sh first." && exit 255; }

if [ -z "$SIGNCONFIG" ]
then
      echo "No SIGNCONFIG provided. Packages will NOT be signed"
else
  if [ -f "$SIGNCONFIG" ]
  then
    echo "Using sign-config from [${SIGNCONFIG}]"
    source $SIGNCONFIG
  else
    echo "[${SIGNCONFIG}] sign config not found"
    exit 255
  fi
fi

echo "Pack [${BUILD_TYPE}] diagtool binaries for [$BUILD_TARGET] from [${DIST_DIR}] to [${OUT_DIR}]"

# Call target-specific packaging
if [ "$BUILD_TARGET" == "linux" ]; then
    echo "Packaging for Linux..."
    cd $BUILD_DIR
    cpack ./
    
    # Copy packages to output directory
    cp *.deb ${OUT_DIR} 2>/dev/null || true
    cp *.tar.gz ${OUT_DIR} 2>/dev/null || true
    
    echo "Linux packages created:"
    ls -la ${OUT_DIR}*.deb ${OUT_DIR}*.tar.gz 2>/dev/null || echo "No packages found"
    
elif [ "$BUILD_TARGET" == "osx" ]; then
    echo "Packaging for macOS..."
    cd $BUILD_DIR
    cpack ./
    
    # Copy packages to output directory  
    cp *.dmg ${OUT_DIR} 2>/dev/null || true
    cp *.tar.gz ${OUT_DIR} 2>/dev/null || true
    
    echo "macOS packages created:"
    ls -la ${OUT_DIR}*.dmg ${OUT_DIR}*.tar.gz 2>/dev/null || echo "No packages found"
    
elif [ "$BUILD_TARGET" == "windows" ]; then
    echo "Packaging for Windows..."
    cd $BUILD_DIR
    cpack ./
    
    # Copy packages to output directory
    cp *.exe ${OUT_DIR} 2>/dev/null || true
    cp *.msi ${OUT_DIR} 2>/dev/null || true
    cp *.zip ${OUT_DIR} 2>/dev/null || true
    
    echo "Windows packages created:"
    ls -la ${OUT_DIR}*.exe ${OUT_DIR}*.msi ${OUT_DIR}*.zip 2>/dev/null || echo "No packages found"
fi

echo "Packaging completed!"
echo ""
echo "Installation instructions:"
echo "For Linux:"
echo "  sudo dpkg -i ${OUT_DIR}cellframe-diagtool*.deb"
echo "  # The install.sh script will automatically register services"
echo ""
echo "Manual service management:"
echo "  sudo systemctl [start|stop|restart|status] cellframe-diagtool"
echo "  systemctl --user [start|stop|restart|status] cellframe-tray"


