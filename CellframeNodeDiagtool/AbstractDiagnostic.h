#ifndef ABSTRACTDIAGNOSTIC_H
#define ABSTRACTDIAGNOSTIC_H

#include <QObject>
#include "qtimer.h"
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QDebug>
#include <QUrl>
#include <QFileInfo>
#include <QCoreApplication>
#include <QProcess>
#include <QString>
#include <QRegularExpression>
#include <QSettings>
#include <QTime>
#include <QFile>

#include <QDir>
#include <QNetworkInterface>

#include "DiagDataManager.h"

class AbstractDiagnostic : public QObject
{
    Q_OBJECT
public:
    explicit AbstractDiagnostic(QObject * parent = nullptr);
    ~AbstractDiagnostic();

private:
    QByteArray fillDiagData();
    int s_timeout{1000};

public:
    void start_diagnostic();
    void stop_diagnostic();
    void set_timeout(int timeout);
    quint64 get_file_size(QString flag, QString path);
    QString get_uptime_string(long sec);
    QString get_memory_string(long num);
    QJsonValue get_mac();

    virtual QJsonObject get_sys_info() = 0;
    virtual QJsonObject get_disk_info() = 0;
    virtual QJsonObject get_process_info(long proc_id = 0, int totalRam = 0) = 0;
    virtual long get_pid(){return 0;}

    QJsonDocument get_full_info(){return s_full_info;}

    QJsonObject roles_processing();

    //CLI
    QJsonObject get_cli_info();

    QStringList get_networks();
    QJsonObject get_net_info(QString net);
    QJsonObject get_mempool_count(QString net);
    QJsonObject get_ledger_count(QString net);
    QJsonObject get_blocks_count(QString net);
    QJsonObject get_events_count(QString net);
    QJsonArray get_nodelist(QString net);
    QJsonObject get_balancer_links(QString net);

    int getTimeout(){return s_timeout;}

public slots:
    void info_update();

public:
    QTimer * s_timer_update;

    QJsonDocument s_full_info;
    QJsonValue s_mac;
    bool s_node_status{false};
    QString s_nodeDataPath{""};
    QString s_jsonFilePath{""};
    QString s_sendedDataFilePath{""};

signals:
    void data_updated(QJsonDocument);

};

#endif // ABSTRACTDIAGNOSTIC_H
