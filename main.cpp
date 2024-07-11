#include <QApplication>
#include <QQmlApplicationEngine>
#include <QIcon>
#include <QQuickWidget>
#include <QSystemTrayIcon>
#include <QQmlContext>
#include <QDebug>

#include <QProcess>

#include "NodeTrayCommandController.h"
#include "DiagnosticWorker.h"

bool findArg(char** begin, char** end, const std::string& option)
{
    return std::find(begin, end, option) != end;
}


int main(int argc, char *argv[])
{

qSetMessagePattern("%{type} %{if-category}%{category}: %{endif}%{function}: %{message}");

#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
#endif
    QApplication app(argc, argv);

    bool start_diag = !findArg(argv, argv+argc,"--no-diag");
    bool start_tray = !findArg(argv, argv+argc,"--no-tray");

    if(start_diag) DiagnosticWorker::getInstance().init();
    if(start_tray) NodeTrayCommandController *trayCommandController = new NodeTrayCommandController();


    return app.exec();
}
