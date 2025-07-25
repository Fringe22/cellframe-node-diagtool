#ifndef DIAGDATAMANAGER_H
#define DIAGDATAMANAGER_H

#include <QJsonObject>
#include <QString>

class DiagDataManager
{
private:
    DiagDataManager();
    ~DiagDataManager();

    QJsonObject loadConfig();
    QJsonObject getDefaultConfig();
    void validateAndFixConfig(QJsonObject &config);
    void writeConfig(QJsonObject &config);

    QString s_nodeDataPath;
    QString s_sendedDataFilePath;
    QString s_jsonFilePath;

    static DiagDataManager* m_instance;

public:
    static DiagDataManager& getInstance();

    QJsonObject getConfig();

    void saveConfig(const QJsonObject &config);

    QVariant getValueByKey(const QString &key);
    QString getNodeDataPath() const;
    QString getSendedDataFilePath() const;
    QString getJsonFilePath() const;
};

#endif // DIAGDATAMANAGER_H
