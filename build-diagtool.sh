#!/bin/bash -e

# Standalone build script for Cellframe Diagtool
set -e

SOURCE=${BASH_SOURCE[0]}
while [ -L "$SOURCE" ]; do # resolve $SOURCE until the file is no longer a symlink
  TARGET=$(readlink "$SOURCE")
  if [[ $TARGET == /* ]]; then
    echo "SOURCE '$SOURCE' is an absolute symlink to '$TARGET'"
    SOURCE=$TARGET
  else
    DIR=$( dirname "$SOURCE" )
    echo "SOURCE '$SOURCE' is a relative symlink to '$TARGET' (relative to '$DIR')"
    SOURCE=$DIR/$TARGET # if $SOURCE was a relative symlink, we need to resolve it relative to the path where the symlink file was located
  fi
done
echo "SOURCE is '$SOURCE'"
RDIR=$( dirname "$SOURCE" )
DIR=$( cd -P "$( dirname "$SOURCE" )" >/dev/null 2>&1 && pwd )
HERE="$DIR"

MHERE="$HERE"

NAME_OUT="$(uname -s)"
case "${NAME_OUT}" in
    Linux*)     MACHINE=Linux;;
    Darwin*)    MACHINE=Mac;;
    CYGWIN*)    MACHINE=Cygwin;;
    MINGW*)     MACHINE=MinGw;;
    MSYS_NT*)   MACHINE=Git;;
    *)          MACHINE="UNKNOWN:${NAME_OUT}"
esac

Help()
{
   echo "cellframe-diagtool standalone build"
   echo "Usage: build-diagtool.sh [debug|release|rwd] [OPTIONS]"
   echo "options:   -DWHATEVER=ANYTHING will be passed to cmake as defines"
   echo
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
    *)
      POSITIONAL_ARGS+=("$1") # save positional arg
      shift # past argument
      ;;
  esac
done

set -- "${POSITIONAL_ARGS[@]}" # restore positional parameters

BUILD_TYPE="${1:-release}"
BUILD_OPTIONS="${@:2}"

DEFAULT_TARGET="linux"
if [ "$MACHINE" == "Mac" ]
then
  DEFAULT_TARGET="osx"
fi

if [ "$MACHINE" == "Linux" ]
then
  DEFAULT_TARGET="linux"
fi

echo "Host machine is $MACHINE"
BUILD_TARGET="${TARGET:-$DEFAULT_TARGET}"

BUILD_DIR=${HERE}/../build_diagtool_${BUILD_TARGET}_${BUILD_TYPE}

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

# Set CMake build type
if [ "${BUILD_TYPE}" = "debug" ]; then
    BUILD_OPTIONS[${#BUILD_OPTIONS[@]}]="-DCMAKE_BUILD_TYPE=Debug"
elif [ "${BUILD_TYPE}" = "rwd" ]; then
    BUILD_OPTIONS[${#BUILD_OPTIONS[@]}]="-DCMAKE_BUILD_TYPE=RelWithDebInfo"
else
    BUILD_OPTIONS[${#BUILD_OPTIONS[@]}]="-DCMAKE_BUILD_TYPE=Release"
fi

# Set target architecture for cross-compilation
if [ "$BUILD_TARGET" == "linux" ]; then
    # Detect target architecture
    ARCH=$(uname -m)
    case $ARCH in
        x86_64)
            BUILD_OPTIONS[${#BUILD_OPTIONS[@]}]="-DCPACK_TARGET_ARCHITECTURE=amd64"
            ;;
        aarch64|arm64)
            BUILD_OPTIONS[${#BUILD_OPTIONS[@]}]="-DCPACK_TARGET_ARCHITECTURE=arm64"
            ;;
        armv7l)
            BUILD_OPTIONS[${#BUILD_OPTIONS[@]}]="-DCPACK_TARGET_ARCHITECTURE=armhf"
            ;;
        *)
            echo "Warning: Unknown architecture $ARCH"
            ;;
    esac
fi

# Setup build environment
mkdir -p ${BUILD_DIR}/build
mkdir -p ${BUILD_DIR}/dist

if [ "$MACHINE" != "Mac" ]
then
  NPROC="$(nproc)"
else
  NPROC="$(sysctl -n hw.ncpu)"
fi

echo "Build [${BUILD_TYPE}] diagtool for [$BUILD_TARGET] in [${BUILD_DIR}] on $NPROC threads"
echo "with options: [${BUILD_OPTIONS[@]}]"

cd ${BUILD_DIR}/build

# Set CMAKE and MAKE commands based on target
CMAKE=("cmake")
MAKE=("make")

# Use standalone CMakeLists.txt
export INSTALL_ROOT=${BUILD_DIR}/dist
# Copy standalone CMakeLists.txt and sources to build directory
cp ${HERE}/standalone-CMakeLists.txt ${BUILD_DIR}/build/CMakeLists.txt
cp -r ${HERE}/CellframeNodeDiagtool ${BUILD_DIR}/build/
cp -r ${HERE}/CellframeNodeTray ${BUILD_DIR}/build/
cp ${HERE}/main.cpp ${BUILD_DIR}/build/
cp ${HERE}/install.sh ${BUILD_DIR}/build/
# Copy service files
cp ${HERE}/cellframe-diagtool.service ${BUILD_DIR}/build/
cp ${HERE}/cellframe-tray.service ${BUILD_DIR}/build/
# Copy plist file if it exists
[ -f ${HERE}/com.demlabs.cellframe-diagtool.plist ] && cp ${HERE}/com.demlabs.cellframe-diagtool.plist ${BUILD_DIR}/build/ || true
echo "Running: ${CMAKE[@]} . ${BUILD_OPTIONS[@]}"
"${CMAKE[@]}" . ${BUILD_OPTIONS[@]}

echo "Building with ${NPROC} parallel jobs..."
"${MAKE[@]}" -j $NPROC

echo "Installing to ${INSTALL_ROOT}..."
"${MAKE[@]}" install DESTDIR=${INSTALL_ROOT}

echo "Build completed successfully!"
echo "Output directory: ${BUILD_DIR}"
echo "Binaries location: ${INSTALL_ROOT}/opt/cellframe-tools/bin/"

# List built files
echo "Built files:"
find ${INSTALL_ROOT} -type f -executable 2>/dev/null || true
