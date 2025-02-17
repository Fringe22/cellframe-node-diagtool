cmake_minimum_required(VERSION 3.10)

project(cellframe-diagtool)

if(DEFINED ENV{OSXCROSS_HOST})
    message(STATUS "[*] Using OSXCROSS for build (OSXCROSS_HOST is set)")

    SET(Qt5_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5")
    SET(Qt5Core_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Core")
    SET(Qt5Qml_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Qml")
    SET(Qt5Network_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Network")
    SET(Qt5Quick_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Quick")
    SET(Qt5Gui_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Gui")
    SET(Qt5PacketProtocol_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5PacketProtocol")
    SET(Qt5AccessibilitySupport_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5AccessibilitySupport")
    SET(Qt5ThemeSupport_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5ThemeSupport")
    SET(Qt5FontDatabaseSupport_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5FontDatabaseSupport")
    SET(Qt5GraphicsSupport_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5GraphicsSupport")
    SET(Qt5PrintSupport_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5PrintSupport")
    SET(Qt5Widgets_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Widgets")
    SET(Qt5ClipboardSupport_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5ClipboardSupport")
    SET(Qt5EventDispatcherSupport_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5EventDispatcherSupport")
    SET(Qt5Svg_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Svg")
    SET(Qt5Zlib_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5Zlib")
    SET(Qt5VirtualKeyboard_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5VirtualKeyboard")
    SET(Qt5QmlModels_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5QmlModels")
    SET(Qt5WebSockets_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5WebSockets")
    SET(Qt5QuickWidgets_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5QuickWidgets")
    SET(Qt5QuickControls2_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5QuickControls2")
    SET(Qt5QmlWorkerScript_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5QmlWorkerScript")
    set(Qt5QmlImportScanner_DIR "/opt/osxcross/qt-5.15.13/lib/cmake/Qt5QmlImportScanner")
endif()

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
