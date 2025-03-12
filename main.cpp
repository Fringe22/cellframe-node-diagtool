#include <QDebug>

#include <QSystemSemaphore>
#include <QSharedMemory>
#include <sys/stat.h>
#include <memory>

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
        qWarning() << QString("The application '%1' is already running.").arg(appName);
        return false;
    }

    return true;
}

int main(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);
    app.setApplicationName("cellframe-diagtool");

    qSetMessagePattern(QStringLiteral(
        "[%{time h:mm:ss}] "
        "%{if-debug}\x1b[36m[DBG]\x1b[37m%{endif}"
        "%{if-info}\x1b[32m[INF]\x1b[37m%{endif}"
        "%{if-warning}\x1b[35m[WRN]\x1b[37m%{endif}"
        "%{if-critical}\x1b[31m[CRT]\x1b[37m%{endif}"
        "%{if-fatal}\x1b[1;31m[FATAL]\x1b[37m%{endif}"
      //"%{appname} %{pid} %{threadid} "
      //"%{file}:%{line} %{function} "
        " %{if-category}%{category} %{endif}%{message}"
        "\x1b[0m"
    ));
    
    if (!SingleApplicationTest(app.applicationName()))
        return 1;

    DiagnosticWorker::getInstance().init();

    return app.exec();
}
