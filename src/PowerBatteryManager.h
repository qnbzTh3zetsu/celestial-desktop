#pragma once

#include <QObject>
#include <QSet>
#include <QString>
#include <QTimer>
#include <QVariantList>

class NotificationManager;

class PowerBatteryManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool batteryPresent READ batteryPresent NOTIFY updated)
    Q_PROPERTY(int batteryPercent READ batteryPercent NOTIFY updated)
    Q_PROPERTY(bool charging READ charging NOTIFY updated)
    Q_PROPERTY(bool lowBattery READ lowBattery NOTIFY updated)
    Q_PROPERTY(QString statusText READ statusText NOTIFY updated)
    Q_PROPERTY(QString currentUserName READ currentUserName CONSTANT)
    Q_PROPERTY(QVariantList bluetoothBatteries READ bluetoothBatteries NOTIFY updated)

public:
    explicit PowerBatteryManager(QObject *parent = nullptr);

    void setNotificationManager(NotificationManager *manager);

    bool batteryPresent() const;
    int batteryPercent() const;
    bool charging() const;
    bool lowBattery() const;
    QString statusText() const;
    QString currentUserName() const;
    QVariantList bluetoothBatteries() const;

    Q_INVOKABLE void refresh();
    Q_INVOKABLE bool verifyPassword(const QString &password) const;

signals:
    void updated();

private:
    void checkLaptopBattery();
    void checkBluetoothBatteries();

    NotificationManager *m_notifications = nullptr;
    QTimer m_timer;
    bool m_batteryPresent = false;
    int m_batteryPercent = 100;
    bool m_charging = false;
    bool m_warned20 = false;
    bool m_warned10 = false;
    QSet<QString> m_warnedBtDevices;
    QVariantList m_bluetoothBatteries;
};
