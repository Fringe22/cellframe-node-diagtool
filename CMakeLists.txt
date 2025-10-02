cmake_minimum_required(VERSION 3.16)

# Get version from version.mk
execute_process(
    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/scripts/get-version.sh --full
    OUTPUT_VARIABLE PROJECT_VERSION_FULL
    OUTPUT_STRIP_TRAILING_WHITESPACE
    RESULT_VARIABLE VERSION_RESULT
)

if(NOT VERSION_RESULT EQUAL 0)
    message(FATAL_ERROR "Failed to get version from version.mk")
endif()

execute_process(
    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/scripts/get-version.sh --major
    OUTPUT_VARIABLE PROJECT_VERSION_MAJOR
    OUTPUT_STRIP_TRAILING_WHITESPACE
)

execute_process(
    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/scripts/get-version.sh --minor
    OUTPUT_VARIABLE PROJECT_VERSION_MINOR
    OUTPUT_STRIP_TRAILING_WHITESPACE
)

execute_process(
    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/scripts/get-version.sh --patch
    OUTPUT_VARIABLE PROJECT_VERSION_PATCH
    OUTPUT_STRIP_TRAILING_WHITESPACE
)

project(cellframe-diagtool 
    VERSION ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}.${PROJECT_VERSION_PATCH}
    DESCRIPTION "Cellframe Node Diagnostic Tool"
    LANGUAGES CXX C
)

# Use full version for packaging
set(PROJECT_VERSION ${PROJECT_VERSION_FULL})

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Build configuration
option(BUILD_SHARED_LIBS "Build shared libraries" OFF)
option(BUILD_STANDALONE "Build as standalone application" ON)
option(INSTALL_WITH_NODE "Install in node directory structure" ON)
option(ENABLE_PACKAGING "Enable packaging support" ON)
option(INSTALL_SYSTEMD_SERVICE "Install systemd service file" ON)

# Version information
set(PROJECT_VERSION_MAJOR 1)
set(PROJECT_VERSION_MINOR 0)
set(PROJECT_VERSION_PATCH 0)
set(PROJECT_VERSION_SUFFIX "")

# Platform detection and configuration
if(WIN32)
    set(PLATFORM_NAME "windows")
    set(EXECUTABLE_SUFFIX ".exe")
    # Windows CLI path (same directory)
    add_definitions(-DCLI_PATH="cellframe-node-cli.exe")
    if(INSTALL_WITH_NODE)
        set(CMAKE_INSTALL_PREFIX "C:/Program Files/CellframeNode")
    endif()
elseif(APPLE)
    set(PLATFORM_NAME "macos")
    set(EXECUTABLE_SUFFIX "")
    # macOS CLI path (relative)
    add_definitions(-DCLI_PATH="./cellframe-node-cli")
    if(INSTALL_WITH_NODE)
        set(CMAKE_INSTALL_PREFIX "/Applications/CellframeNode.app")
        set(INSTALL_BIN_DIR "Contents/MacOS")
        set(INSTALL_SHARE_DIR "Contents/Resources")
    endif()
elseif(UNIX)
    set(PLATFORM_NAME "linux")
    set(EXECUTABLE_SUFFIX "")
    # Linux CLI path (absolute)
    add_definitions(-DCLI_PATH="/opt/cellframe-node/bin/cellframe-node-cli")
    if(INSTALL_WITH_NODE)
        set(CMAKE_INSTALL_PREFIX "/usr")
    endif()
endif()

# Default install directories
if(NOT DEFINED INSTALL_BIN_DIR)
    set(INSTALL_BIN_DIR "bin")
endif()
if(NOT DEFINED INSTALL_SHARE_DIR)
    set(INSTALL_SHARE_DIR "share")
endif()

message(STATUS "Building for platform: ${PLATFORM_NAME}")
message(STATUS "Project version: ${PROJECT_VERSION}")

# Cross-compilation support for macOS
if(DEFINED ENV{OSXCROSS_HOST})
    message(STATUS "[*] Using OSXCROSS for build (OSXCROSS_HOST is set)")
    SET(Qt5_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5")
    SET(Qt5Core_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Core")
    SET(Qt5Network_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Network")
    SET(Qt5PacketProtocol_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5PacketProtocol")
    SET(Qt5Zlib_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Zlib")
endif()

# Find Qt5
find_package(Qt5 5.15 REQUIRED COMPONENTS Core Network)

# Qt configuration
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

# Include directories
include(GNUInstallDirs)

# Platform-specific CLI paths and configurations
if(WIN32)
    set(CLI_PATH "cellframe-node-cli.exe")
    set(NODE_DATA_PATH "%USERPROFILE%/cellframe-node")
    set(SERVICE_NAME "CellframeDiagtool")
elseif(APPLE)
    set(CLI_PATH "/Applications/CellframeNode.app/Contents/MacOS/cellframe-node-cli")
    set(NODE_DATA_PATH "/Library/Application Support/CellframeNode")
    set(SERVICE_NAME "com.demlabs.cellframe-diagtool")
else() # Linux
    set(CLI_PATH "/opt/cellframe-node/bin/cellframe-node-cli")
    set(NODE_DATA_PATH "/opt/cellframe-node")
    set(SERVICE_NAME "cellframe-diagtool")
endif()

# Configure compile definitions
add_definitions(-DCLI_PATH="${CLI_PATH}")
add_definitions(-DNODE_DATA_PATH="${NODE_DATA_PATH}")
add_definitions(-DPROJECT_VERSION="${PROJECT_VERSION}")

# Common source files
set(COMMON_SOURCES
    ./main.cpp
    ./CellframeNodeDiagtool/DiagnosticWorker.cpp
    ./CellframeNodeDiagtool/DiagDataSendingWorker.cpp
    ./CellframeNodeDiagtool/AbstractDiagnostic.cpp
    ./CellframeNodeDiagtool/NotifyWorker.cpp
    ./CellframeNodeDiagtool/DiagDataManager.cpp
    ./CellframeNodeDiagtool/DiagnosticWorker.h
    ./CellframeNodeDiagtool/DiagDataSendingWorker.h
    ./CellframeNodeDiagtool/AbstractDiagnostic.h
    ./CellframeNodeDiagtool/NotifyWorker.h
    ./CellframeNodeDiagtool/DiagDataManager.h
)

# Platform-specific sources
if(WIN32)
    list(APPEND COMMON_SOURCES
        ./CellframeNodeDiagtool/WinDiagnostic.cpp
        ./CellframeNodeDiagtool/WinDiagnostic.h
        ./CellframeNodeDiagtool/registry.c
        ./CellframeNodeDiagtool/registry.h
    )
elseif(APPLE)
    list(APPEND COMMON_SOURCES
        ./CellframeNodeDiagtool/MacDiagnostic.cpp
        ./CellframeNodeDiagtool/MacDiagnostic.h
    )
else() # Linux
    list(APPEND COMMON_SOURCES
        ./CellframeNodeDiagtool/LinuxDiagnostic.cpp
        ./CellframeNodeDiagtool/LinuxDiagnostic.h
    )
endif()

# Create executable
if(WIN32)
    add_executable(${PROJECT_NAME} WIN32 ${COMMON_SOURCES})
else()
    add_executable(${PROJECT_NAME} ${COMMON_SOURCES})
endif()

# Include directories
target_include_directories(${PROJECT_NAME} PRIVATE 
    ./CellframeNodeDiagtool
    ${CMAKE_CURRENT_BINARY_DIR}
)

# Link libraries
target_link_libraries(${PROJECT_NAME} PRIVATE Qt5::Core Qt5::Network)

# Auto-strip binary in Release builds
if(CMAKE_BUILD_TYPE STREQUAL "Release" AND UNIX)
    add_custom_command(TARGET ${PROJECT_NAME} POST_BUILD
        COMMAND strip $<TARGET_FILE:${PROJECT_NAME}>
        COMMENT "Stripping debug symbols from ${PROJECT_NAME}"
    )
endif()

# Platform-specific linking
if(WIN32)
    target_link_libraries(${PROJECT_NAME} PRIVATE psapi)
endif()

# Compiler-specific options
if(MSVC)
    target_compile_options(${PROJECT_NAME} PRIVATE /W4)
else()
    target_compile_options(${PROJECT_NAME} PRIVATE -Wall -Wextra -Wpedantic)
endif()

# Installation configuration
if(WIN32)
    set(INSTALL_BIN_DIR ".")
    set(INSTALL_CONFIG_DIR "config")
    set(INSTALL_SERVICE_DIR "service")
elseif(APPLE)
    set(INSTALL_BIN_DIR "${CMAKE_INSTALL_BINDIR}")
    set(INSTALL_CONFIG_DIR "/Library/Application Support/CellframeNode/etc")
    set(INSTALL_SERVICE_DIR "/Library/LaunchDaemons")
else() # Linux
    set(INSTALL_BIN_DIR "${CMAKE_INSTALL_BINDIR}")
    set(INSTALL_CONFIG_DIR "${CMAKE_INSTALL_SYSCONFDIR}/cellframe-diagtool")
    set(INSTALL_SERVICE_DIR "lib/systemd/system")
endif()

# Install executable
install(TARGETS ${PROJECT_NAME}
    RUNTIME DESTINATION ${INSTALL_BIN_DIR}
)


# Create custom install target to bypass preinstall issues
add_custom_target(install_minimal
    COMMAND ${CMAKE_COMMAND} -E make_directory \${DESTDIR}/usr/bin
    COMMAND ${CMAKE_COMMAND} -E copy $<TARGET_FILE:${PROJECT_NAME}> \${DESTDIR}/usr/bin/
    DEPENDS ${PROJECT_NAME}
    COMMENT "Installing ${PROJECT_NAME} to \${DESTDIR}/usr/bin"
)

# Packaging configuration
if(ENABLE_PACKAGING)
    # Platform-specific settings are handled in cmake/packaging.cmake
    include(cmake/packaging.cmake)
else()
    message(WARNING "ENABLE_PACKAGING is OFF, skipping packaging configuration")
endif()

# Service files installation
if(UNIX AND NOT APPLE AND INSTALL_SYSTEMD_SERVICE)
    configure_file(
        ${CMAKE_CURRENT_SOURCE_DIR}/packaging/linux/cellframe-diagtool.service.in
        ${CMAKE_CURRENT_BINARY_DIR}/cellframe-diagtool.service
        @ONLY
    )
    install(FILES ${CMAKE_CURRENT_BINARY_DIR}/cellframe-diagtool.service
        DESTINATION ${INSTALL_SERVICE_DIR}
        COMPONENT Service
    )
endif()

# macOS LaunchDaemon
if(APPLE)
    configure_file(
        ${CMAKE_CURRENT_SOURCE_DIR}/packaging/macos/com.demlabs.cellframe-diagtool.plist.in
        ${CMAKE_CURRENT_BINARY_DIR}/com.demlabs.cellframe-diagtool.plist
        @ONLY
    )
    install(FILES ${CMAKE_CURRENT_BINARY_DIR}/com.demlabs.cellframe-diagtool.plist
        DESTINATION ${INSTALL_SERVICE_DIR}
        COMPONENT Service
    )
endif()

# Windows service configuration
if(WIN32)
    install(FILES packaging/windows/install-service.bat
        DESTINATION ${INSTALL_SERVICE_DIR}
        COMPONENT Service
    )
    install(FILES packaging/windows/uninstall-service.bat
        DESTINATION ${INSTALL_SERVICE_DIR}
        COMPONENT Service
    )
endif()

# Configuration files
configure_file(
    ${CMAKE_CURRENT_SOURCE_DIR}/config/diagdata.json.in
    ${CMAKE_CURRENT_BINARY_DIR}/diagdata.json
    @ONLY
)

install(FILES ${CMAKE_CURRENT_BINARY_DIR}/diagdata.json
    DESTINATION ${INSTALL_CONFIG_DIR}
    COMPONENT Configuration
)

# Documentation
if(WIN32)
    install(FILES README.md LICENSE
        DESTINATION "doc"
        COMPONENT Documentation
    )
else()
    install(FILES README.md LICENSE
        DESTINATION ${CMAKE_INSTALL_DOCDIR}
        COMPONENT Documentation
    )
endif()

# Build summary
message(STATUS "")
message(STATUS "Build configuration summary:")
message(STATUS "  Platform: ${PLATFORM_NAME}")
message(STATUS "  Version: ${PROJECT_VERSION}")
message(STATUS "  CLI Path: ${CLI_PATH}")
message(STATUS "  Node Data Path: ${NODE_DATA_PATH}")
message(STATUS "  Install prefix: ${CMAKE_INSTALL_PREFIX}")
message(STATUS "  Binary directory: ${INSTALL_BIN_DIR}")
message(STATUS "  Config directory: ${INSTALL_CONFIG_DIR}")
message(STATUS "  Service directory: ${INSTALL_SERVICE_DIR}")
message(STATUS "  Packaging enabled: ${ENABLE_PACKAGING}")
message(STATUS "")
