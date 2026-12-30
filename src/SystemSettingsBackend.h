#pragma once

#include <QObject>
#include <QSettings>
#include <QString>

class SystemSettingsBackend : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString desktopMode READ desktopMode WRITE setDesktopMode NOTIFY desktopModeChanged)
    Q_PROPERTY(QString themeMode READ themeMode WRITE setThemeMode NOTIFY themeModeChanged)
    Q_PROPERTY(QString langCode READ langCode WRITE setLangCode NOTIFY langCodeChanged)
    Q_PROPERTY(QString countryTimezone READ countryTimezone WRITE setCountryTimezone NOTIFY countryTimezoneChanged)
    Q_PROPERTY(int outputVolume READ outputVolume WRITE setOutputVolume NOTIFY audioChanged)
    Q_PROPERTY(int inputVolume READ inputVolume WRITE setInputVolume NOTIFY audioChanged)
    Q_PROPERTY(int screenBrightness READ screenBrightness WRITE setScreenBrightness NOTIFY brightnessChanged)

    Q_PROPERTY(bool permCamera READ permCamera WRITE setPermCamera NOTIFY privacyChanged)
    Q_PROPERTY(bool permMicrophone READ permMicrophone WRITE setPermMicrophone NOTIFY privacyChanged)
    Q_PROPERTY(bool permLocation READ permLocation WRITE setPermLocation NOTIFY privacyChanged)
    Q_PROPERTY(bool permTelemetry READ permTelemetry WRITE setPermTelemetry NOTIFY privacyChanged)
    Q_PROPERTY(bool permLockPreviews READ permLockPreviews WRITE setPermLockPreviews NOTIFY privacyChanged)

public:
    explicit SystemSettingsBackend(QObject *parent = nullptr);

    QString desktopMode() const;
    void setDesktopMode(const QString &mode);

    QString themeMode() const;
    void setThemeMode(const QString &mode);

    QString langCode() const;
    void setLangCode(const QString &code);

    QString countryTimezone() const;
    void setCountryTimezone(const QString &tz);

    int outputVolume() const;
    void setOutputVolume(int percent);

    int inputVolume() const;
    void setInputVolume(int percent);

    int screenBrightness() const;
    void setScreenBrightness(int percent);

    bool permCamera() const;
    void setPermCamera(bool enabled);

    bool permMicrophone() const;
    void setPermMicrophone(bool enabled);

    bool permLocation() const;
    void setPermLocation(bool enabled);

    bool permTelemetry() const;
    void setPermTelemetry(bool enabled);

    bool permLockPreviews() const;
    void setPermLockPreviews(bool enabled);

    Q_INVOKABLE void resetSafePrivacyDefaults();
    Q_INVOKABLE void refreshHardware();

signals:
    void desktopModeChanged();
    void themeModeChanged();
    void langCodeChanged();
    void countryTimezoneChanged();
    void audioChanged();
    void brightnessChanged();
    void privacyChanged();

private:
    QSettings m_settings;
    QString m_desktopMode;
    QString m_themeMode;
    QString m_langCode;
    QString m_countryTimezone;
    int m_outputVolume = 75;
    int m_inputVolume = 65;
    int m_screenBrightness = 80;

    bool m_permCamera = false;
    bool m_permMicrophone = false;
    bool m_permLocation = false;
    bool m_permTelemetry = false;
    bool m_permLockPreviews = false;
};
