#pragma once

#include <QObject>
#include <QProcess>
#include <QString>
#include <QStringList>
#include <QTimer>

class SystemInstallerBackend : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool installing READ installing NOTIFY stateChanged)
    Q_PROPERTY(bool complete READ complete NOTIFY stateChanged)
    Q_PROPERTY(bool hasError READ hasError NOTIFY stateChanged)
    Q_PROPERTY(bool isLiveEnvironment READ isLiveEnvironment CONSTANT)
    Q_PROPERTY(double progress READ progress NOTIFY stateChanged)
    Q_PROPERTY(QString stageText READ stageText NOTIFY stateChanged)
    Q_PROPERTY(QString errorCode READ errorCode NOTIFY stateChanged)
    Q_PROPERTY(QString errorText READ errorText NOTIFY stateChanged)
    Q_PROPERTY(QString fullLog READ fullLog NOTIFY stateChanged)
    Q_PROPERTY(QStringList troubleshootingTips READ troubleshootingTips NOTIFY stateChanged)
    Q_PROPERTY(bool mokEnabled READ mokEnabled WRITE setMokEnabled NOTIFY mokChanged)
    Q_PROPERTY(QString mokCode READ mokCode NOTIFY mokChanged)
    Q_PROPERTY(QString mokStatus READ mokStatus NOTIFY mokChanged)

public:
    explicit SystemInstallerBackend(QObject *parent = nullptr);

    bool installing() const;
    bool complete() const;
    bool hasError() const;
    bool isLiveEnvironment() const;
    double progress() const;
    QString stageText() const;
    QString errorCode() const;
    QString errorText() const;
    QString fullLog() const;
    QStringList troubleshootingTips() const;

    Q_INVOKABLE void startInstall(
        const QString &language,
        const QString &timezone,
        const QString &targetDevice,
        const QString &partitionMode,
        const QString &fullName,
        const QString &userName,
        const QString &hostName,
        const QString &password,
        bool requireLockPassword
    );
    Q_INVOKABLE void reset();
    Q_INVOKABLE void simulateDiagnosticError();
    Q_INVOKABLE void copyReportToClipboard() const;
    Q_INVOKABLE void regenerateMokCode();
    Q_INVOKABLE void copyMokCodeToClipboard() const;
    Q_INVOKABLE bool enrollMokNow();

    bool mokEnabled() const;
    void setMokEnabled(bool enabled);
    QString mokCode() const;
    QString mokStatus() const;

signals:
    void stateChanged();
    void mokChanged();

private:
    void appendLog(const QString &line);
    void setFailure(const QString &code, const QString &summary, const QStringList &tips);

    QProcess *m_process = nullptr;
    QTimer m_simTimer;
    bool m_installing = false;
    bool m_complete = false;
    bool m_hasError = false;
    double m_progress = 0.0;
    QString m_stageText;
    QString m_errorCode;
    QString m_errorText;
    QStringList m_logs;
    QStringList m_tips;
    QString m_pendingUser;
    QString m_lastPlanJson;
    bool m_mokEnabled = true;
    QString m_mokCode;
    QString m_mokStatus;
};
