import QtQuick 2.5
import QtQuick.Controls 2.5
import Qt.labs.platform 1.1
import QtQuick.Window 2.3
import QtQuick.Dialogs 1.1

ApplicationWindow {
    id: systemTrayApplicationWindow
    visible: false

    property bool flagAutoCheck:false

    Menu {
        id: menu

//        MenuItem {
//            text: qsTr("Run CLI")
//            onTriggered: trayCommandController.runCli()
//        }

//        MenuItem {
//            text: qsTr("Run TOOL")
//            onTriggered: trayCommandController.runTool()
//        }

        Menu{
            id: dirsMenu
            title: qsTr("Open dir")

            MenuItem {
                text: qsTr("Configs")
                    onTriggered: trayCommandController.openDir("/etc")
            }
            MenuItem {
                text: qsTr("Wallets")
                    onTriggered: trayCommandController.openDir("/var/lib/wallet")
            }
            MenuItem {
                text: qsTr("Logs")
                    onTriggered: trayCommandController.openDir("/var/log/")
            }
        }

        Menu{
            title: qsTr("Service")
            MenuItem {
                id: autostartItemMenu
                text: qsTr("Set autostart cellframe-node")

                checkable: true

                onCheckedChanged:
                {
                    if(checked && !flagAutoCheck)
                        trayCommandController.serviceCommand(1)
                    else if(!checked && !flagAutoCheck)
                        trayCommandController.serviceCommand(2)
                }
            }
            MenuItem {
                text: qsTr("Stop cellframe-node")
                onTriggered: trayCommandController.serviceCommand(3)
            }
            MenuItem {
                text: qsTr("Start cellframe-node")
                onTriggered: trayCommandController.serviceCommand(4)
            }
            MenuItem {
                text: qsTr("Restart cellframe-node")
                onTriggered: trayCommandController.serviceCommand(5)
            }
        }
    }

    SystemTrayIcon {
        visible: true
        id: systemTrayIcon

        icon.mask: true
        icon.source: "qrc:/cellframe-node-logo.svg"

        menu: menu

        onActivated:
        {
            flagAutoCheck = true
            trayCommandController.serviceCommand(0)
        }
        Component.onCompleted:
        {
            flagAutoCheck = true
            trayCommandController.serviceCommand(0)
        }
    }

    Connections{
        target: trayCommandController
        function onSigResultStatus(status)
        {
//            console.log(status)
            autostartItemMenu.checked = status

            if(flagAutoCheck)
                flagAutoCheck = false

        }

        function onSigShowMessage(title, message)
        {
            systemTrayIcon.showMessage(title, message, "qrc:/cellframe-node-logo.svg", 5000)
        }
    }
}

