#ifndef DIAGDATASENDINGWORKER_H
#define DIAGDATASENDINGWORKER_H

#include <QObject>
#include <QTcpServer>
#include <QTcpSocket>
#include <QTextCodec>
#include <QUrl>
#include <QTimer>

#include <QJsonDocument>
#include <QJsonObject>

#include <QNetworkAccessManager>
#include <QHttpPart>
#include <QHttpMultiPart>
#include <QNetworkReply>

class DiagDataSendingWorker : public QTcpServer
{
    Q_OBJECT
public:
    explicit DiagDataSendingWorker(QTcpServer *parent = nullptr);

    void sendData(QJsonDocument diagdata, QString mac);

private slots:
    void startServer();
    void onNewConnection();
    void onClientDisconnect();


private:
    QTimer *s_timer_restart;
    QList<QTcpSocket*> s_tcpSocketList;

    QStringList m_urls;
    QNetworkAccessManager *m_netMngr;

public:
    bool serverStatus{false};

};

#endif // DIAGDATASENDINGWORKER_H
