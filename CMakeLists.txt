cmake_minimum_required(VERSION 3.10)

project(cellframe-diagtool)

find_package(Qt5 5.15 REQUIRED COMPONENTS
   Core
   Qml
   Quick
   Widgets
   QuickWidgets
   QuickControls2
   QmlWorkerScript
  )

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)


if(UNIX)
    if(DARWIN)
        add_definitions(-DCLI_PATH="./cellframe-node-cli")
        add_executable(${PROJECT_NAME}
            ./CellframeNodeDiagtool/DiagnosticWorker.cpp
            ./CellframeNodeDiagtool/DiagDataSendingWorker.cpp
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
            ./CellframeNodeDiagtool/DiagDataSendingWorker.cpp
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
    add_executable(${PROJECT_NAME} WIN32
        ./CellframeNodeDiagtool/DiagnosticWorker.cpp
        ./CellframeNodeDiagtool/DiagDataSendingWorker.cpp
        ./CellframeNodeDiagtool/AbstractDiagnostic.cpp
        ./CellframeNodeDiagtool/registry.c
        ./CellframeNodeDiagtool/WinDiagnostic.cpp
        ./CellframeNodeDiagtool/NotifyWorker.cpp
        ./CellframeNodeTray/NodeTrayCommandController.cpp
        ./CellframeNodeTray/qml.qrc
        ./CellframeNodeTray/Resources.qrc
        ./main.cpp
    )


endif()

target_include_directories(${PROJECT_NAME} PRIVATE ./CellframeNodeDiagtool)
target_include_directories(${PROJECT_NAME} PRIVATE ./CellframeNodeTray)

find_package(Qt5 COMPONENTS QmlImportScanner)
qt5_import_qml_plugins(${PROJECT_NAME})


target_link_libraries(${PROJECT_NAME} PRIVATE Qt5::Core Qt5::Network Qt5::Widgets  Qt5::Core
    Qt5::Network
    Qt5::Quick
    Qt5::QuickControls2
    Qt5::QmlWorkerScript
)

if (WIN32)
target_link_libraries(${PROJECT_NAME} PUBLIC psapi)
endif()
