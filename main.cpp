#include <QApplication>
#include <QQmlApplicationEngine>
#include <QIcon>
#include <QQuickWidget>
#include <QSystemTrayIcon>
#include <QQmlContext>
#include <QDebug>

#include <QProcess>

#include <QSystemSemaphore>
#include <QSharedMemory>
#include <QScreen>
#include <sys/stat.h>
#include <memory>

#include "NodeTrayCommandController.h"
#include "DiagnosticWorker.h"



bool SingleApplicationTest(const QString &appName)
{
    static QSystemSemaphore semaphore("<"+appName+" uniq semaphore id>", 1);
    semaphore.acquire();

#ifndef Q_OS_WIN32
    QSharedMemory nix_fix_shared_memory("<"+appName+" uniq memory id>");
    if(nix_fix_shared_memory.attach())
    {
        nix_fix_shared_memory.detach();
    }
#endif

    static QSharedMemory sharedMemory("<"+appName+" uniq memory id>");
    bool is_running;
    if (sharedMemory.attach())
    {
        is_running = true;
    }
    else
    {
        sharedMemory.create(1);
        is_running = false;
    }

    semaphore.release();

    if(is_running)
    {
        QMessageBox msgBox;
        msgBox.setIcon(QMessageBox::Warning);
        msgBox.setText(QObject::tr("The application '%1' is already running.").arg(appName));
        msgBox.exec();
        return false;
    }

    return true;
}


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
    else
    {
        QString appName = "cellframe-node-tray";

        if (!SingleApplicationTest(appName))
            return 1;

        QCoreApplication::setApplicationName(appName);

        NodeTrayCommandController *trayCommandController = new NodeTrayCommandController();
    }

    qDebug() << "Desctop session" << getDesctopSession();

    return app->exec();
}
