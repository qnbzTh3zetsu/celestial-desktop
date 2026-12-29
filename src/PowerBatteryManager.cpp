#include "PowerBatteryManager.h"
#include "NotificationManager.h"

#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusMessage>
#include <QDBusObjectPath>
#include <QDBusReply>
#include <QDir>
#include <QFile>
#include <QProcess>
#include <QTextStream>
#include <QVariantMap>

PowerBatteryManager::PowerBatteryManager(QObject *parent)
    : QObject(parent)
{
    m_timer.setInterval(15000);
    connect(&m_timer, &QTimer::timeout, this, &PowerBatteryManager::refresh);
    m_timer.start();
    refresh();
}

void PowerBatteryManager::setNotificationManager(NotificationManager *manager)
{
    m_notifications = manager;
    refresh();
}

bool PowerBatteryManager::batteryPresent() const { return m_batteryPresent; }
int PowerBatteryManager::batteryPercent() const { return m_batteryPercent; }
bool PowerBatteryManager::charging() const { return m_charging; }
bool PowerBatteryManager::lowBattery() const { return m_batteryPresent && !m_charging && m_batteryPercent <= 20; }

QString PowerBatteryManager::statusText() const
{
    if (!m_batteryPresent)
        return QStringLiteral("AC Power");
    if (m_charging)
        return QStringLiteral("%1%").arg(m_batteryPercent);
    return QStringLiteral("%1%").arg(m_batteryPercent);
}

QString PowerBatteryManager::currentUserName() const
{
    const QString user = qEnvironmentVariable("USER");
    return user.isEmpty() ? QStringLiteral("Celestial User") : user;
}

QVariantList PowerBatteryManager::bluetoothBatteries() const
{
    return m_bluetoothBatteries;
}

void PowerBatteryManager::refresh()
{
    checkLaptopBattery();
    checkBluetoothBatteries();
    emit updated();
}

void PowerBatteryManager::checkLaptopBattery()
{
    QDir psDir(QStringLiteral("/sys/class/power_supply"));
    const QStringList entries = psDir.entryList(QStringList() << QStringLiteral("BAT*"), QDir::Dirs | QDir::NoDotAndDotDot);

    if (entries.isEmpty()) {
        m_batteryPresent = false;
        m_batteryPercent = 100;
        m_charging = true;
        return;
    }

    const QString batPath = psDir.absoluteFilePath(entries.first());
    QFile capFile(batPath + QStringLiteral("/capacity"));
    QFile statusFile(batPath + QStringLiteral("/status"));

    int percent = 100;
    if (capFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        percent = QString::fromUtf8(capFile.readAll()).trimmed().toInt();
        capFile.close();
    }

    QString status = QStringLiteral("Discharging");
    if (statusFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        status = QString::fromUtf8(statusFile.readAll()).trimmed();
        statusFile.close();
    }

    m_batteryPresent = true;
    m_batteryPercent = qBound(0, percent, 100);
    m_charging = (status.compare(QStringLiteral("Charging"), Qt::CaseInsensitive) == 0 ||
                  status.compare(QStringLiteral("Full"), Qt::CaseInsensitive) == 0);

    if (m_charging || m_batteryPercent > 25) {
        m_warned20 = false;
        m_warned10 = false;
    }

    if (m_notifications && !m_charging) {
        if (m_batteryPercent <= 10 && !m_warned10) {
            m_warned10 = true;
            m_notifications->addNotification(
                QStringLiteral("Power"),
                QStringLiteral("Critical Battery (%1%)").arg(m_batteryPercent),
                QStringLiteral("Laptop battery is critically low. Connect your charger now."),
                QStringLiteral("power"),
                QString(),
                QStringLiteral("laptop-battery-10")
            );
        } else if (m_batteryPercent <= 20 && !m_warned20) {
            m_warned20 = true;
            m_notifications->addNotification(
                QStringLiteral("Power"),
                QStringLiteral("Low Battery (%1%)").arg(m_batteryPercent),
                QStringLiteral("Laptop battery is at %1%. Plug in soon or enable Power Saver.").arg(m_batteryPercent),
                QStringLiteral("power"),
                QString(),
                QStringLiteral("laptop-battery-20")
            );
        }
    }
}

void PowerBatteryManager::checkBluetoothBatteries()
{
    m_bluetoothBatteries.clear();
    QDBusMessage msg = QDBusMessage::createMethodCall(
        QStringLiteral("org.bluez"),
        QStringLiteral("/"),
        QStringLiteral("org.freedesktop.DBus.ObjectManager"),
        QStringLiteral("GetManagedObjects")
    );
    QDBusMessage reply = QDBusConnection::systemBus().call(msg, QDBus::Block, 400);
    if (reply.type() != QDBusMessage::ReplyMessage || reply.arguments().isEmpty())
        return;

    const auto arg = reply.arguments().at(0).value<QDBusArgument>();
    arg.beginMap();
    while (!arg.atEnd()) {
        arg.beginMapEntry();
        QDBusObjectPath path;
        arg >> path;

        QVariantMap interfaces;
        arg >> interfaces;
        arg.endMapEntry();

        if (interfaces.contains(QStringLiteral("org.bluez.Device1")) &&
            interfaces.contains(QStringLiteral("org.bluez.Battery1"))) {
            const QVariantMap devProps = interfaces.value(QStringLiteral("org.bluez.Device1")).toMap();
            const QVariantMap batProps = interfaces.value(QStringLiteral("org.bluez.Battery1")).toMap();

            const bool connected = devProps.value(QStringLiteral("Connected")).toBool();
            const QString name = devProps.value(QStringLiteral("Alias"),
                                                devProps.value(QStringLiteral("Name"), QStringLiteral("Bluetooth Device"))).toString();
            const int pct = batProps.value(QStringLiteral("Percentage")).toInt();

            QVariantMap item;
            item[QStringLiteral("path")] = path.path();
            item[QStringLiteral("name")] = name;
            item[QStringLiteral("connected")] = connected;
            item[QStringLiteral("percentage")] = pct;
            m_bluetoothBatteries.append(item);

            if (connected && pct <= 20) {
                if (m_notifications && !m_warnedBtDevices.contains(path.path())) {
                    m_warnedBtDevices.insert(path.path());
                    m_notifications->addNotification(
                        QStringLiteral("Bluetooth"),
                        QStringLiteral("Bluetooth Battery Low"),
                        QStringLiteral("%1 battery is at %2%. Recharge your device soon.").arg(name).arg(pct),
                        QStringLiteral("bluetooth"),
                        QString(),
                        QStringLiteral("bt-bat-") + path.path()
                    );
                }
            } else if (pct > 25) {
                m_warnedBtDevices.remove(path.path());
            }
        }
    }
    arg.endMap();
}

bool PowerBatteryManager::verifyPassword(const QString &password) const
{
    if (password.isEmpty())
        return false;

    const QString user = currentUserName();
    QProcess proc;
    proc.start(QStringLiteral("su"), QStringList() << QStringLiteral("-c") << QStringLiteral("true") << user);
    if (!proc.waitForStarted(1000))
        return false;
    proc.write((password + QStringLiteral("\n")).toUtf8());
    proc.closeWriteChannel();
    proc.waitForFinished(3000);
    return proc.exitStatus() == QProcess::NormalExit && proc.exitCode() == 0;
}
