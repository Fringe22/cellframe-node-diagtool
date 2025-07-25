cmake_minimum_required(VERSION 3.16)

project(cellframe-diagtool VERSION 1.0.0 LANGUAGES CXX C)

# Set C++ standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Enable automatic MOC, RCC and UIC
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# Cross-compilation support for macOS
if(DEFINED ENV{OSXCROSS_HOST})
    message(STATUS "[*] Using OSXCROSS for build (OSXCROSS_HOST is set)")
    set(Qt6_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6")
    set(Qt6Core_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6Core")
    set(Qt6Network_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6Network")
endif()

# Find Qt6 components
find_package(Qt6 6.2 REQUIRED COMPONENTS
    Core
    Network
)

# Common source files for all platforms
set(COMMON_SOURCES
    main.cpp
    CellframeNodeDiagtool/AbstractDiagnostic.cpp
    CellframeNodeDiagtool/AbstractDiagnostic.h
    CellframeNodeDiagtool/DiagDataManager.cpp
    CellframeNodeDiagtool/DiagDataManager.h
    CellframeNodeDiagtool/DiagnosticWorker.cpp
    CellframeNodeDiagtool/DiagnosticWorker.h
    CellframeNodeDiagtool/DiagDataSendingWorker.cpp
    CellframeNodeDiagtool/DiagDataSendingWorker.h
    CellframeNodeDiagtool/NotifyWorker.cpp
    CellframeNodeDiagtool/NotifyWorker.h
)

# Platform-specific source files and definitions
if(APPLE)
    # macOS specific
    add_definitions(-DCLI_PATH="/Applications/CellframeNode.app/Contents/MacOS/cellframe-node-cli")
    set(PLATFORM_SOURCES
        CellframeNodeDiagtool/MacDiagnostic.cpp
        CellframeNodeDiagtool/MacDiagnostic.h
    )
elseif(UNIX)
    # Linux specific
    add_definitions(-DCLI_PATH="/opt/cellframe-node/bin/cellframe-node-cli")
    set(PLATFORM_SOURCES
        CellframeNodeDiagtool/LinuxDiagnostic.cpp
        CellframeNodeDiagtool/LinuxDiagnostic.h
    )
elseif(WIN32)
    # Windows specific
    add_definitions(-DCLI_PATH="cellframe-node-cli.exe")
    set(PLATFORM_SOURCES
        CellframeNodeDiagtool/WinDiagnostic.cpp
        CellframeNodeDiagtool/WinDiagnostic.h
        CellframeNodeDiagtool/registry.c
        CellframeNodeDiagtool/registry.h
    )
endif()

# Create executable
add_executable(${PROJECT_NAME}
    ${COMMON_SOURCES}
    ${PLATFORM_SOURCES}
)

# Include directories
target_include_directories(${PROJECT_NAME} PRIVATE 
    CellframeNodeDiagtool
)

# Link libraries
target_link_libraries(${PROJECT_NAME} PRIVATE 
    Qt6::Core 
    Qt6::Network
)

# Platform-specific libraries
if(WIN32)
    target_link_libraries(${PROJECT_NAME} PRIVATE psapi)
endif()
