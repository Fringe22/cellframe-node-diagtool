#include "DiagDataManager.h"
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QFile>
#include <QDebug>
#ifdef Q_OS_WIN
#include <psapi.h>
#include <tlhelp32.h>
#include "registry.h"
#include <pdh.h>
#include <windows.h>
#include <tlhelp32.h>
#include "registry.h"
#endif

DiagDataManager* DiagDataManager::m_instance = nullptr;

#ifdef WIN32
LONG DapConfigToolController::GetDWORDRegKey(HKEY hKey, const std::wstring &strValueName, DWORD &nValue, DWORD nDefaultValue)
{
    nValue = nDefaultValue;
    DWORD dwBufferSize(sizeof(DWORD));
    DWORD nResult(0);
    LONG nError = ::RegQueryValueExW(hKey,
                                     strValueName.c_str(),
                                     0,
                                     NULL,
                                     reinterpret_cast<LPBYTE>(&nResult),
                                     &dwBufferSize);
    if (ERROR_SUCCESS == nError)
    {
        nValue = nResult;
    }
    return nError;
}


LONG DapConfigToolController::GetBoolRegKey(HKEY hKey, const std::wstring &strValueName, bool &bValue, bool bDefaultValue)
{
    DWORD nDefValue((bDefaultValue) ? 1 : 0);
    DWORD nResult(nDefValue);
    LONG nError = GetDWORDRegKey(hKey, strValueName.c_str(), nResult, nDefValue);
    if (ERROR_SUCCESS == nError)
    {
        bValue = (nResult != 0) ? true : false;
    }
    return nError;
}


LONG DapConfigToolController::GetStringRegKey(HKEY hKey, const std::wstring &strValueName, std::wstring &strValue, const std::wstring &strDefaultValue)
{
    strValue = strDefaultValue;
    WCHAR szBuffer[512];
    DWORD dwBufferSize = sizeof(szBuffer);
    ULONG nError;
    nError = RegQueryValueExW(hKey, strValueName.c_str(), 0, NULL, (LPBYTE)szBuffer, &dwBufferSize);
    if (ERROR_SUCCESS == nError)
    {
        strValue = szBuffer;
    }
    return nError;
}
#endif


DiagDataManager::DiagDataManager()
{
#ifdef Q_OS_LINUX
    s_nodeDataPath = "/opt/cellframe-node";
    s_sendedDataFilePath = "/tmp/lastSendedData.json";
#elif defined(Q_OS_WIN)
    s_nodeDataPath = QString("%1/cellframe-node").arg(regGetUsrPath());
    s_sendedDataFilePath = QString("%1/cellframe-node/lastSendedDiagData.json").arg(regGetUsrPath());
#elif defined(Q_OS_MACOS)
    s_nodeDataPath = QString("/Library/Application Support/CellframeNode/");
    s_sendedDataFilePath = "/tmp/lastSendedData.json";
#endif

    s_jsonFilePath = QString("%1/etc/diagdata.json").arg(s_nodeDataPath);
}

DiagDataManager::~DiagDataManager() {}

DiagDataManager& DiagDataManager::getInstance()
{
    if (m_instance == nullptr) {
        m_instance = new DiagDataManager();
    }
    return *m_instance;
}

QJsonObject DiagDataManager::getConfig()
{
    QJsonObject config = loadConfig();
    validateAndFixConfig(config);
    return config;
}

QJsonObject DiagDataManager::loadConfig()
{   qDebug() << "loadConfig" << s_jsonFilePath;
    QFile file(s_jsonFilePath);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
    {
        qWarning() << "Failed to open config file. Creating a new one...";
        QJsonObject newDiagData = getDefaultConfig();
        writeConfig(newDiagData);
        return newDiagData;
    }

    QByteArray jsonData = file.readAll();
    file.close();

    QJsonDocument jsonDoc = QJsonDocument::fromJson(jsonData);
    if (jsonDoc.isNull() || !jsonDoc.isObject())
    {
        qWarning() << "Invalid JSON format. Creating a new config...";
        QJsonObject newDiagData = getDefaultConfig();
        writeConfig(newDiagData);
        return newDiagData;
    }

    return jsonDoc.object();
}

void DiagDataManager::writeConfig(QJsonObject &config)
{
    QFile file(s_jsonFilePath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        qWarning() << "Failed to open config file for writing.";
        return;
    }

    QJsonDocument doc(config);
    file.write(doc.toJson());
    file.close();
}

void DiagDataManager::validateAndFixConfig(QJsonObject &config)
{
    bool hasUpdate = false;

    QJsonObject defaultConfig = getDefaultConfig();

    for (const QString &key : defaultConfig.keys())
    {
        if (!config.contains(key))
        {
            config[key] = defaultConfig[key];
            qDebug() << "Added missing field:" << key;
            hasUpdate = true;
        }
    }

    if (config.contains("allowed_data") && config["allowed_data"].isObject())
    {
        QJsonObject allowedData = config["allowed_data"].toObject();
        QJsonObject defaultAllowedData = defaultConfig["allowed_data"].toObject();
        for (const QString &key : defaultAllowedData.keys())
        {
            if (!allowedData.contains(key))
            {
                allowedData[key] = defaultAllowedData[key];
                qDebug() << "Added missing field in allowed_data:" << key;
                hasUpdate = true;
            }
        }
        config["allowed_data"] = allowedData;
    }
    else
    {
        config["allowed_data"] = defaultConfig["allowed_data"];
        qDebug() << "Added missing object: allowed_data";
        hasUpdate = true;
    }

    if (!config.contains("telemetry_urls") || !config["telemetry_urls"].isArray())
    {
        config["telemetry_urls"] = QJsonArray({"https://telemetry.cellframe.net/diag_report", "https://engine-minkowski.kelvpn.com/diag_report"});
        qDebug() << "Added missing field: telemetry_urls";
        hasUpdate = true;
    }

    if (!config.contains("notify_urls") || !config["notify_urls"].isArray())
    {
        config["notify_urls"] = QJsonArray();
        qDebug() << "Added missing field: notify_urls";
        hasUpdate = true;
    }

    if(hasUpdate)
        writeConfig(config);

    // if (!config.contains("last_send_data_path")) {
    //     config["last_send_data_path"] = s_sendedDataFilePath;
    //     qDebug() << "Added missing field: last_send_data_path";
    // }
}

void DiagDataManager::saveConfig(const QJsonObject &config)
{
    QFile file(s_jsonFilePath);
    if (file.open(QIODevice::WriteOnly | QIODevice::Text))
    {
        QJsonDocument jsonDoc(config);
        file.write(jsonDoc.toJson(QJsonDocument::Indented));
        file.close();
        qDebug() << "Configuration saved to file:" << s_jsonFilePath;
    }
    else
    {
        qWarning() << "Error saving config file!";
    }
}

QJsonObject DiagDataManager::getDefaultConfig()
{
    QJsonObject rootObject;
    rootObject["category"] = "other";
    rootObject["enabled"] = "true";
    rootObject["send_data_delay"] = "30000";

    QJsonArray telemetry_urls = QJsonArray({"https://telemetry.cellframe.net/diag_report", "https://engine-minkowski.kelvpn.com/diag_report"});
    rootObject["telemetry_urls"] = telemetry_urls;
    rootObject["notify_urls"] = QJsonArray();

    QJsonObject allowedData;
    allowedData["cli_data"] = true;
    allowedData["system"] = true;
    allowedData["process"] = true;
    allowedData["roles"] = true;
    rootObject["allowed_data"] = allowedData;

    // rootObject["last_send_data_path"] = s_sendedDataFilePath;

    return rootObject;
}

QVariant DiagDataManager::getValueByKey(const QString &key)
{
    QJsonObject config = getConfig();
    if (config.contains(key))
    {
        return config[key].toVariant();
    }
    else
    {
        qWarning() << "Key not found:" << key;
        return QVariant();
    }
}

QString DiagDataManager::getNodeDataPath() const
{
    return s_nodeDataPath;
}

QString DiagDataManager::getSendedDataFilePath() const
{
    return s_sendedDataFilePath;
}

QString DiagDataManager::getJsonFilePath() const
{
    return s_jsonFilePath;
}
