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

QString getDesctopSession()
{
    return qgetenv("DESKTOP_SESSION");
}

int main(int argc, char *argv[])
{

qSetMessagePattern("%{type} %{if-category}%{category}: %{endif}%{function}: %{message}");

#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
#endif
    
    bool start_tray = findArg(argv, argv+argc,"--tray");

    QCoreApplication *app = start_tray?(new QApplication(argc, argv)):(new QCoreApplication(argc, argv)); 
    if(!start_tray) DiagnosticWorker::getInstance().init();
    else NodeTrayCommandController *trayCommandController = new NodeTrayCommandController();

    qDebug() << "Desctop session" << getDesctopSession();

    return app->exec();
}
