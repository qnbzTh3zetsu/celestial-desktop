#include "SystemSettingsBackend.h"

#include <QDir>
#include <QFile>
#include <QProcess>
#include <QRegularExpression>

SystemSettingsBackend::SystemSettingsBackend(QObject *parent)
    : QObject(parent)
    , m_settings(QStringLiteral("CelestialOS"), QStringLiteral("DesktopShell"))
{
    const QString savedMode = m_settings.value(QStringLiteral("appearance/desktopMode"), QStringLiteral("macos")).toString();
    m_desktopMode = (savedMode == QStringLiteral("win11")) ? QStringLiteral("win11") : QStringLiteral("macos");
    m_themeMode = m_settings.value(QStringLiteral("appearance/themeMode"), QStringLiteral("Cosmic Liquid Glass")).toString();
    m_langCode = m_settings.value(QStringLiteral("locale/langCode"), QStringLiteral("en")).toString();
    m_countryTimezone = m_settings.value(QStringLiteral("locale/countryTimezone"), QStringLiteral("Philippines — Asia/Manila (UTC+8)")).toString();

    m_permCamera = m_settings.value(QStringLiteral("privacy/camera"), false).toBool();
    m_permMicrophone = m_settings.value(QStringLiteral("privacy/microphone"), false).toBool();
    m_permLocation = m_settings.value(QStringLiteral("privacy/location"), false).toBool();
    m_permTelemetry = m_settings.value(QStringLiteral("privacy/telemetry"), false).toBool();
    m_permLockPreviews = m_settings.value(QStringLiteral("privacy/lockPreviews"), false).toBool();

    refreshHardware();
}

QString SystemSettingsBackend::desktopMode() const { return m_desktopMode; }
void SystemSettingsBackend::setDesktopMode(const QString &mode)
{
    const QString normalized = (mode == QStringLiteral("win11")) ? QStringLiteral("win11") : QStringLiteral("macos");
    if (m_desktopMode == normalized) return;
    m_desktopMode = normalized;
    m_settings.setValue(QStringLiteral("appearance/desktopMode"), m_desktopMode);
    m_settings.sync();
    emit desktopModeChanged();
}

QString SystemSettingsBackend::themeMode() const { return m_themeMode; }
void SystemSettingsBackend::setThemeMode(const QString &mode)
{
    if (m_themeMode == mode || mode.isEmpty()) return;
    m_themeMode = mode;
    m_settings.setValue(QStringLiteral("appearance/themeMode"), m_themeMode);
    m_settings.sync();
    emit themeModeChanged();
}

QString SystemSettingsBackend::langCode() const { return m_langCode; }
void SystemSettingsBackend::setLangCode(const QString &code)
{
    if (m_langCode == code || code.isEmpty()) return;
    m_langCode = code;
    m_settings.setValue(QStringLiteral("locale/langCode"), m_langCode);
    m_settings.sync();
    emit langCodeChanged();
}

QString SystemSettingsBackend::countryTimezone() const { return m_countryTimezone; }
void SystemSettingsBackend::setCountryTimezone(const QString &tz)
{
    if (m_countryTimezone == tz || tz.isEmpty()) return;
    m_countryTimezone = tz;
    m_settings.setValue(QStringLiteral("locale/countryTimezone"), m_countryTimezone);
    m_settings.sync();
    emit countryTimezoneChanged();
}

int SystemSettingsBackend::outputVolume() const { return m_outputVolume; }
void SystemSettingsBackend::setOutputVolume(int percent)
{
    percent = qBound(0, percent, 100);
    if (m_outputVolume == percent) return;
    m_outputVolume = percent;
    QProcess::startDetached(QStringLiteral("pactl"), {QStringLiteral("set-sink-volume"), QStringLiteral("@DEFAULT_SINK@"), QStringLiteral("%1%").arg(percent)});
    emit audioChanged();
}

int SystemSettingsBackend::inputVolume() const { return m_inputVolume; }
void SystemSettingsBackend::setInputVolume(int percent)
{
    percent = qBound(0, percent, 100);
    if (m_inputVolume == percent) return;
    m_inputVolume = percent;
    QProcess::startDetached(QStringLiteral("pactl"), {QStringLiteral("set-source-volume"), QStringLiteral("@DEFAULT_SOURCE@"), QStringLiteral("%1%").arg(percent)});
    emit audioChanged();
}

int SystemSettingsBackend::screenBrightness() const { return m_screenBrightness; }
void SystemSettingsBackend::setScreenBrightness(int percent)
{
    percent = qBound(5, percent, 100);
    if (m_screenBrightness == percent) return;
    m_screenBrightness = percent;
    QProcess::startDetached(QStringLiteral("brightnessctl"), {QStringLiteral("set"), QStringLiteral("%1%").arg(percent)});
    emit brightnessChanged();
}

bool SystemSettingsBackend::permCamera() const { return m_permCamera; }
void SystemSettingsBackend::setPermCamera(bool enabled)
{
    if (m_permCamera == enabled) return;
    m_permCamera = enabled;
    m_settings.setValue(QStringLiteral("privacy/camera"), m_permCamera);
    m_settings.sync();
    emit privacyChanged();
}

bool SystemSettingsBackend::permMicrophone() const { return m_permMicrophone; }
void SystemSettingsBackend::setPermMicrophone(bool enabled)
{
    if (m_permMicrophone == enabled) return;
    m_permMicrophone = enabled;
    m_settings.setValue(QStringLiteral("privacy/microphone"), m_permMicrophone);
    m_settings.sync();
    emit privacyChanged();
}

bool SystemSettingsBackend::permLocation() const { return m_permLocation; }
void SystemSettingsBackend::setPermLocation(bool enabled)
{
    if (m_permLocation == enabled) return;
    m_permLocation = enabled;
    m_settings.setValue(QStringLiteral("privacy/location"), m_permLocation);
    m_settings.sync();
    emit privacyChanged();
}

bool SystemSettingsBackend::permTelemetry() const { return m_permTelemetry; }
void SystemSettingsBackend::setPermTelemetry(bool enabled)
{
    if (m_permTelemetry == enabled) return;
    m_permTelemetry = enabled;
    m_settings.setValue(QStringLiteral("privacy/telemetry"), m_permTelemetry);
    m_settings.sync();
    emit privacyChanged();
}

bool SystemSettingsBackend::permLockPreviews() const { return m_permLockPreviews; }
void SystemSettingsBackend::setPermLockPreviews(bool enabled)
{
    if (m_permLockPreviews == enabled) return;
    m_permLockPreviews = enabled;
    m_settings.setValue(QStringLiteral("privacy/lockPreviews"), m_permLockPreviews);
    m_settings.sync();
    emit privacyChanged();
}

void SystemSettingsBackend::resetSafePrivacyDefaults()
{
    m_permCamera = false;
    m_permMicrophone = false;
    m_permLocation = false;
    m_permTelemetry = false;
    m_permLockPreviews = false;
    m_settings.setValue(QStringLiteral("privacy/camera"), false);
    m_settings.setValue(QStringLiteral("privacy/microphone"), false);
    m_settings.setValue(QStringLiteral("privacy/location"), false);
    m_settings.setValue(QStringLiteral("privacy/telemetry"), false);
    m_settings.setValue(QStringLiteral("privacy/lockPreviews"), false);
    m_settings.sync();
    emit privacyChanged();
}

void SystemSettingsBackend::refreshHardware()
{
    QProcess pactl;
    pactl.start(QStringLiteral("pactl"), {QStringLiteral("get-sink-volume"), QStringLiteral("@DEFAULT_SINK@")});
    if (pactl.waitForFinished(400) && pactl.exitCode() == 0) {

const QString out = QString::fromUtf8(pactl.readAllStandardOutput());
const auto match = QRegularExpression(QStringLiteral("(\\d+)%")).match(out);
if (match.hasMatch())
m_outputVolume = qBound(0, match.captured(1).toInt(), 100);
}
QDir blDir(QStringLiteral("/sys/class/backlight"));
const QStringList blEntries = blDir.entryList(QDir::Dirs | QDir::NoDotAndDotDot);
if (!blEntries.isEmpty()) {
const QString base = blDir.absoluteFilePath(blEntries.first());
QFile curF(base + QStringLiteral("/brightness"));
QFile maxF(base + QStringLiteral("/max_brightness"));
if (curF.open(QIODevice::ReadOnly) && maxF.open(QIODevice::ReadOnly)) {
const double cur = QString::fromUtf8(curF.readAll()).trimmed().toDouble();
const double mx = QString::fromUtf8(maxF.readAll()).trimmed().toDouble();
if (mx > 0)
m_screenBrightness = qBound(5, qRound((cur / mx) * 100.0), 100);
}
}
emit audioChanged();
emit brightnessChanged();
}
