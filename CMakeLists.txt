cmake_minimum_required(VERSION 3.10)

project(cellframe-diagtool)
set(CMAKE_CXX_STANDARD 17)


if(DEFINED ENV{OSXCROSS_HOST})
    message(STATUS "[*] Using OSXCROSS for build (OSXCROSS_HOST is set)")

    SET(Qt5_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5")
    SET(Qt5Core_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Core")
    SET(Qt5Network_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Network")
    SET(Qt5PacketProtocol_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5PacketProtocol")
    SET(Qt5Zlib_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Zlib")

endif()

find_package(Qt5 5.15 REQUIRED COMPONENTS
   Core
   Network
)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

if(UNIX)
    if(DARWIN)
        add_definitions(-DCLI_PATH="/Applications/CellframeNode.app/Contents/MacOS/cellframe-node-cli")
        add_executable(${PROJECT_NAME}
            ./CellframeNodeDiagtool/DiagnosticWorker.cpp
            ./CellframeNodeDiagtool/DiagDataSendingWorker.cpp
            ./CellframeNodeDiagtool/AbstractDiagnostic.cpp
            ./CellframeNodeDiagtool/MacDiagnostic.cpp
            ./CellframeNodeDiagtool/NotifyWorker.cpp
            ./main.cpp
            CellframeNodeDiagtool/DiagDataManager.h CellframeNodeDiagtool/DiagDataManager.cpp

        )
    endif()

    if(LINUX)
        add_definitions(-DCLI_PATH="/opt/cellframe-node/bin/cellframe-node-cli")
        add_executable(${PROJECT_NAME}
            ./CellframeNodeDiagtool/DiagnosticWorker.cpp
            ./CellframeNodeDiagtool/DiagDataSendingWorker.cpp
            ./CellframeNodeDiagtool/AbstractDiagnostic.cpp
            ./CellframeNodeDiagtool/LinuxDiagnostic.cpp
            ./CellframeNodeDiagtool/NotifyWorker.cpp
            ./main.cpp
            CellframeNodeDiagtool/DiagDataManager.h CellframeNodeDiagtool/DiagDataManager.cpp
        )
    endif()

endif()

if(WIN32)
    add_definitions(-DCLI_PATH="cellframe-node-cli.exe")
    add_executable(${PROJECT_NAME} WIN32
        ./CellframeNodeDiagtool/DiagnosticWorker.cpp
        ./CellframeNodeDiagtool/DiagDataSendingWorker.cpp
        ./CellframeNodeDiagtool/AbstractDiagnostic.cpp
        ./CellframeNodeDiagtool/registry.c
        ./CellframeNodeDiagtool/WinDiagnostic.cpp
        ./CellframeNodeDiagtool/NotifyWorker.cpp
        ./main.cpp
        CellframeNodeDiagtool/DiagDataManager.h CellframeNodeDiagtool/DiagDataManager.cpp

    )
endif()

target_include_directories(${PROJECT_NAME} PRIVATE ./CellframeNodeDiagtool)

target_link_libraries(${PROJECT_NAME} PRIVATE Qt5::Core Qt5::Network)

if (WIN32)
    target_link_libraries(${PROJECT_NAME} PUBLIC psapi)
endif()
