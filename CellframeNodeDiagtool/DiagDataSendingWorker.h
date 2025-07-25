#ifndef DIAGDATASENDINGWORKER_H
#define DIAGDATASENDINGWORKER_H

#include <QObject>
#include <QTcpServer>
#include <QTcpSocket>
#include <QUrl>
#include <QTimer>
#include <QSettings>

#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QJsonArray>

#include <QNetworkAccessManager>
#include <QHttpPart>
#include <QHttpMultiPart>
#include <QNetworkReply>

class DiagDataSendingWorker : public QTcpServer
{
    Q_OBJECT
public:
    explicit DiagDataSendingWorker(QTcpServer *parent = nullptr);

    void sendData(QJsonDocument diagdata, QString mac, bool sendLastClient = false);
    void sendNotifyData(QJsonDocument notifyData, QString urlNotify);

private slots:
    void startServer();
    void onNewConnection();
    void onClientDisconnect();
    void onReadyRead();

private:
    QTimer *s_timer_restart;
    QList<QTcpSocket*> s_tcpSocketList;

    QNetworkAccessManager *m_netMngr;

    bool f_sendingDataToServer{true};

public:
    bool serverStatus{false};

signals:
    void sigNewClient();

};

#endif // DIAGDATASENDINGWORKER_H
