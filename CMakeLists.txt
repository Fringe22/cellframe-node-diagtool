cmake_minimum_required(VERSION 3.10)

project(cellframe-diagtool)

find_package(Qt5 5.15 REQUIRED COMPONENTS
    Core
    Network
    Gui
    Widgets
    Qml
    QuickWidgets
)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)


if(UNIX)
    if(DARWIN)
        add_definitions(-DCLI_PATH="./cellframe-node-cli")
        add_executable(${PROJECT_NAME}
            ./CellframeNodeDiagtool/DiagnosticWorker.cpp
            ./CellframeNodeDiagtool/AbstractDiagnostic.cpp
            ./CellframeNodeDiagtool/MacDiagnostic.cpp
            ./CellframeNodeDiagtool/NotifyWorker.cpp
            ./CellframeNodeTray/NodeTrayCommandController.cpp
            ./CellframeNodeTray/qml.qrc
            ./CellframeNodeTray/Resources.qrc
            ./main.cpp
        )
    endif()

    if(LINUX)
        add_definitions(-DCLI_PATH="/opt/cellframe-node/bin/cellframe-node-cli")
        add_executable(${PROJECT_NAME}
            ./CellframeNodeDiagtool/DiagnosticWorker.cpp
            ./CellframeNodeDiagtool/AbstractDiagnostic.cpp
            ./CellframeNodeDiagtool/LinuxDiagnostic.cpp
            ./CellframeNodeDiagtool/NotifyWorker.cpp
            ./CellframeNodeTray/NodeTrayCommandController.cpp
            ./CellframeNodeTray/qml.qrc
            ./CellframeNodeTray/Resources.qrc
            ./main.cpp
        )
    endif()

endif()

if(WIN32)
    add_definitions(-DCLI_PATH="cellframe-node-cli.exe")
    add_executable(${PROJECT_NAME}
        ./CellframeNodeDiagtool/DiagnosticWorker.cpp
        ./CellframeNodeDiagtool/AbstractDiagnostic.cpp
        ./CellframeNodeDiagtool/registry.c
        ./CellframeNodeDiagtool/WinDiagnostic.cpp
        ./CellframeNodeDiagtool/NotifyWorker.cpp
        ./CellframeNodeTray/NodeTrayCommandController.cpp
        ./CellframeNodeTray/qml.qrc
        ./CellframeNodeTray/Resources.qrc
        ./main.cpp
    )

    qt5_import_plugins(${PROJECT_NAME} INCLUDE Qt5::QtQuick2Plugin Qt5::QtQuickControls2Plugin)

endif()

target_include_directories(${PROJECT_NAME} PRIVATE ./CellframeNodeDiagtool)
target_include_directories(${PROJECT_NAME} PRIVATE ./CellframeNodeTray)

target_link_libraries(${PROJECT_NAME}
        PUBLIC Qt5::Core Qt5::Gui Qt5::Network Qt5::Widgets Qt5::Qml Qt5::QuickWidgets
)


qt5_import_plugins(${PROJECT_NAME}
    INCLUDE
    qtquick2plugin
    Qt5::QtQuickControls2Plugin
    Qt5::QtQuick2Plugin
    Qt5::QtQuickLayoutsPlugin
    Qt5::QtQuickTemplates2Plugin
    Qt5::QtQuickWindowPlugin
    Qt5::QtQuick2WindowPlugin
    Qt5::QWindowsIntegrationPlugin

)

if (WIN32)
target_link_libraries(${PROJECT_NAME} PUBLIC psapi)
endif()


