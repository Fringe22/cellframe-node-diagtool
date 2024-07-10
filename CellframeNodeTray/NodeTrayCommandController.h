#ifndef NODETRAYCOMMANDCONTROLLER_H
#define NODETRAYCOMMANDCONTROLLER_H

#include <QObject>
#include <QDebug>
#include <QProcess>
#include <QDir>
#include <QDesktopServices>
#include <QUrl>
#include <QMessageBox>

#include <QQmlEngine>

#ifdef WIN32
#include <windows.h>
#endif

class NodeTrayCommandController : public QObject
{
    Q_OBJECT
public:
    explicit NodeTrayCommandController(QObject *parent = nullptr);


    enum TypeServiceCommands{
        Status = 0,
        EnableAutostart = 1,
        DisableAutostart,
        Stop,
        Start,
        Restart
    };Q_ENUM(TypeServiceCommands)

    Q_INVOKABLE void runCli();
    Q_INVOKABLE void runTool();
    Q_INVOKABLE void openDir(const QString &dirName);
    Q_INVOKABLE void serviceCommand(TypeServiceCommands type);

    void showMessage(const QString msg = "Could not find cellframe-node-config",
                     const QMessageBox::Icon icn = QMessageBox::Warning);

private:
    bool m_statusInitConftool{false};
    QString m_confToolPath{""};
    QString m_configDir{""};

private:
    bool initConfTool();
    QString getConfigPath();
    QString sendRequest(QString req);


signals:
    Q_INVOKABLE void sigResultStatus(bool status);
    Q_INVOKABLE void sigShowMessage(QString title, QString message);
};

#endif // NODETRAYCOMMANDCONTROLLER_H
