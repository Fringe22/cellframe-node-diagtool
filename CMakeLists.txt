cmake_minimum_required(VERSION 3.16)

project(cellframe-diagtool)

# Set C++ standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(DEFINED ENV{OSXCROSS_HOST})
    message(STATUS "[*] Using OSXCROSS for build (OSXCROSS_HOST is set)")

    SET(Qt6_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6")
    SET(Qt6Core_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6Core")
    SET(Qt6Qml_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6Qml")
    SET(Qt6Network_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6Network")
    SET(Qt6Quick_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6Quick")
    SET(Qt6Gui_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6Gui")
    SET(Qt6Widgets_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6Widgets")
    SET(Qt6Svg_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6Svg")
    SET(Qt6QuickWidgets_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6QuickWidgets")
    SET(Qt6QuickControls2_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6QuickControls2")
    set(Qt6QmlImportScanner_DIR "/opt/osxcross/qt-6.8.2/lib/cmake/Qt6QmlImportScanner")
endif()

find_package(Qt6 6.2 REQUIRED COMPONENTS
   Core
   Qml
   Quick
   Widgets
   QuickWidgets
   QuickControls2
)

# Enable automatic MOC, RCC and UIC
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# Platform-specific source files
set(COMMON_SOURCES
    ./CellframeNodeDiagtool/DiagnosticWorker.cpp
    ./CellframeNodeDiagtool/DiagDataSendingWorker.cpp
    ./CellframeNodeDiagtool/AbstractDiagnostic.cpp
    ./CellframeNodeDiagtool/NotifyWorker.cpp
    ./CellframeNodeTray/NodeTrayCommandController.cpp
    # ./CellframeNodeTray/qml.qrc
    # ./CellframeNodeTray/Resources.qrc
    ./main.cpp
)

if(UNIX)
    if(APPLE)
        add_definitions(-DCLI_PATH="./cellframe-node-cli")
        add_executable(${PROJECT_NAME}
            ${COMMON_SOURCES}
            ./CellframeNodeDiagtool/MacDiagnostic.cpp
        )
    else()
        add_definitions(-DCLI_PATH="/opt/cellframe-node/bin/cellframe-node-cli")
        add_executable(${PROJECT_NAME}
            ${COMMON_SOURCES}
            ./CellframeNodeDiagtool/LinuxDiagnostic.cpp
        )
    endif()
elseif(WIN32)
    add_definitions(-DCLI_PATH="cellframe-node-cli.exe")
    add_executable(${PROJECT_NAME}
        ${COMMON_SOURCES}
        ./CellframeNodeDiagtool/registry.c
        ./CellframeNodeDiagtool/WinDiagnostic.cpp
    )
    
    # Set as Windows application
    set_target_properties(${PROJECT_NAME} PROPERTIES WIN32_EXECUTABLE TRUE)
endif()

target_include_directories(${PROJECT_NAME} PRIVATE ./CellframeNodeDiagtool)
target_include_directories(${PROJECT_NAME} PRIVATE ./CellframeNodeTray)

# Link Qt6 libraries
target_link_libraries(${PROJECT_NAME} PRIVATE 
    Qt6::Core 
    Qt6::Network 
    Qt6::Widgets
    # Qt6::Quick
    # Qt6::QuickControls2
)

# Windows-specific libraries
if(WIN32)
    target_link_libraries(${PROJECT_NAME} PRIVATE psapi)
endif()

# # Import QML plugins
# find_package(Qt6 COMPONENTS QmlImportScanner)
# if(Qt6QmlImportScanner_FOUND)
#     qt6_import_qml_plugins(${PROJECT_NAME})
# endif()
