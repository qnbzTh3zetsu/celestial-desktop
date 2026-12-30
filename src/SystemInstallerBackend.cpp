#include "SystemInstallerBackend.h"

#include <QClipboard>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRandomGenerator>
#include <QSysInfo>

SystemInstallerBackend::SystemInstallerBackend(QObject *parent)
    : QObject(parent)
{
    m_stageText = QStringLiteral("Ready to install Celestial OS 1.0");
    regenerateMokCode();
    m_simTimer.setInterval(260);
    connect(&m_simTimer, &QTimer::timeout, this, [this]() {
        m_progress = qMin(1.0, m_progress + 0.05);
        if (m_progress < 0.25) {
            m_stageText = QStringLiteral("Preparing partitions & verifying Celestial OS image…");
            appendLog(QStringLiteral("[STAGE 1/4] Verifying target volume & partition table..."));
        } else if (m_progress < 0.55) {
            m_stageText = QStringLiteral("Deploying Liquid Glass desktop & Celestial-Dark theme…");
            appendLog(QStringLiteral("[STAGE 2/4] Extracting Celestial OS 1.0 squashfs & Celestial-Dark icons..."));
        } else if (m_progress < 0.85) {
            m_stageText = QStringLiteral("Configuring user '%1' & Celestial Lock Screen…").arg(m_pendingUser);
            appendLog(QStringLiteral("[STAGE 3/4] Provisioning user '%1' and PAM Lock Screen rules...").arg(m_pendingUser));
        } else if (m_progress < 0.99) {
            m_stageText = QStringLiteral("Installing UEFI bootloader & Plymouth splash…");
            appendLog(QStringLiteral("[STAGE 4/4] Writing GRUB EFI entries & Celestial Plymouth theme..."));
        } else {
            m_stageText = QStringLiteral("Celestial OS 1.0 installation complete!");
            appendLog(QStringLiteral("[DONE] Celestial OS 1.0 installation finished with exit code 0."));
            m_installing = false;
            m_complete = true;
            m_simTimer.stop();
        }
        emit stateChanged();
    });
}

bool SystemInstallerBackend::installing() const { return m_installing; }
bool SystemInstallerBackend::complete() const { return m_complete; }
bool SystemInstallerBackend::hasError() const { return m_hasError; }
bool SystemInstallerBackend::isLiveEnvironment() const
{
    return QFile::exists(QStringLiteral("/run/live/medium")) ||
           QFile::exists(QStringLiteral("/cdrom/casper"));
}
double SystemInstallerBackend::progress() const { return m_progress; }
QString SystemInstallerBackend::stageText() const { return m_stageText; }
QString SystemInstallerBackend::errorCode() const { return m_errorCode; }
QString SystemInstallerBackend::errorText() const { return m_errorText; }
QString SystemInstallerBackend::fullLog() const { return m_logs.join(QStringLiteral("\n")); }
QStringList SystemInstallerBackend::troubleshootingTips() const { return m_tips; }

void SystemInstallerBackend::appendLog(const QString &line)
{
    const QString ts = QDateTime::currentDateTime().toString(QStringLiteral("HH:mm:ss.zzz"));
    m_logs.append(QStringLiteral("[%1] %2").arg(ts, line));
}

void SystemInstallerBackend::setFailure(const QString &code, const QString &summary, const QStringList &tips)
{
    m_simTimer.stop();
    m_installing = false;
    m_complete = false;
    m_hasError = true;
    m_errorCode = code;
    m_errorText = summary;
    m_tips = tips;
    m_stageText = QStringLiteral("Installation halted (%1)").arg(code);
    appendLog(QStringLiteral("[ERROR %1] %2").arg(code, summary));

    QFile crashFile(QStringLiteral("/tmp/celestial-installer-crash.log"));
    if (crashFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        crashFile.write(fullLog().toUtf8());
        crashFile.close();
    }
    emit stateChanged();
}

void SystemInstallerBackend::reset()
{
    m_simTimer.stop();
    m_installing = false;
    m_complete = false;
    m_hasError = false;
    m_progress = 0.0;
    m_errorCode.clear();
    m_errorText.clear();
    m_logs.clear();
    m_tips.clear();
    m_stageText = QStringLiteral("Ready to install Celestial OS 1.0");
    emit stateChanged();
}

void SystemInstallerBackend::simulateDiagnosticError()
{
    m_logs.clear();
    appendLog(QStringLiteral("Celestial OS 1.0 Installer Diagnostics · Kernel %1 · Arch %2")
              .arg(QSysInfo::kernelVersion(), QSysInfo::currentCpuArchitecture()));
    appendLog(QStringLiteral("Target mode: %1").arg(isLiveEnvironment() ? QStringLiteral("Live ISO") : QStringLiteral("Host Preview")));
    appendLog(QStringLiteral("[STAGE 1/4] Checking target block device permissions & EFI System Partition..."));
    appendLog(QStringLiteral("[STDERR] parted: /dev/nvme0n1: unrecognised disk label or device busy (errno 16)"));
    setFailure(
        QStringLiteral("ERR_DISK_BUSY_0x16"),
        QStringLiteral("Target storage device is mounted or locked by another process."),
        QStringList()
            << QStringLiteral("1. Unmount any active partitions on the target drive in Celestial Files or Terminal (umount /dev/sdX*).")
            << QStringLiteral("2. Ensure at least 20 GB of free space and a valid GPT/EFI partition table exist.")
            << QStringLiteral("3. Verify Secure Boot / RAID mode is set to AHCI in BIOS/UEFI settings.")
            << QStringLiteral("4. Full crash log saved to /tmp/celestial-installer-crash.log — click 'Copy Crash Report' to share.")
    );
}

void SystemInstallerBackend::copyReportToClipboard() const
{
    if (QClipboard *cb = QGuiApplication::clipboard()) {
        const QString report = QStringLiteral(
            "=== CELESTIAL OS 1.0 INSTALLER CRASH REPORT ===\n"
            "Error Code: %1\n"
            "Summary: %2\n"
            "Kernel: %3 | Arch: %4\n"
            "--- INSTALL PLAN ---\n%5\n"
            "--- EXECUTION LOG ---\n%6\n"
        ).arg(m_errorCode, m_errorText, QSysInfo::kernelVersion(), QSysInfo::currentCpuArchitecture(), m_lastPlanJson, fullLog());
        cb->setText(report);
    }
}

void SystemInstallerBackend::startInstall(
    const QString &language,
    const QString &timezone,
    const QString &targetDevice,
    const QString &partitionMode,
    const QString &fullName,
    const QString &userName,
    const QString &hostName,
    const QString &password,
    bool requireLockPassword
)
{
    if (m_installing)
        return;

    m_pendingUser = userName.isEmpty() ? QStringLiteral("celestial") : userName;
    m_hasError = false;
    m_errorCode.clear();
    m_errorText.clear();
    m_tips.clear();
    m_logs.clear();
    m_complete = false;
    m_installing = true;
    m_progress = 0.04;
    m_stageText = QStringLiteral("Writing installation profile…");

    appendLog(QStringLiteral("Starting Celestial OS 1.0 Installer (Kernel %1, %2)")
              .arg(QSysInfo::kernelVersion(), QSysInfo::currentCpuArchitecture()));

    if (m_pendingUser.contains(QLatin1Char(' ')) || hostName.contains(QLatin1Char(' '))) {
        setFailure(
            QStringLiteral("ERR_INVALID_ACCOUNT_0x02"),
            QStringLiteral("Username and computer hostname cannot contain spaces."),
            QStringList()
                << QStringLiteral("1. Go back to Step 4 (Account) and use lowercase letters/numbers only (e.g. 'celestial').")
                << QStringLiteral("2. Ensure hostname has no spaces (e.g. 'celestial-pc').")
        );
        return;
    }

    QJsonObject cfg;
    cfg[QStringLiteral("language")] = language;
    cfg[QStringLiteral("timezone")] = timezone;
    cfg[QStringLiteral("targetDevice")] = targetDevice;
    cfg[QStringLiteral("partitionMode")] = partitionMode;
    cfg[QStringLiteral("fullName")] = fullName;
    cfg[QStringLiteral("userName")] = m_pendingUser;

cfg[QStringLiteral("hostName")] = hostName;
cfg[QStringLiteral("requireLockPassword")] = requireLockPassword;
    cfg[QStringLiteral("mokEnabled")] = m_mokEnabled;
    cfg[QStringLiteral("mokCode")] = m_mokCode;
m_lastPlanJson = QString::fromUtf8(QJsonDocument(cfg).toJson(QJsonDocument::Indented));
const QString cfgPath = QStringLiteral("/tmp/celestial-install-plan.json");
QFile outFile(cfgPath);
if (!outFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
setFailure(
QStringLiteral("ERR_PLAN_WRITE_0x05"),
QStringLiteral("Failed to write installation plan to /tmp/celestial-install-plan.json."),
QStringList()
<< QStringLiteral("1. Check that /tmp is writable and not full (df -h /tmp).")
<< QStringLiteral("2. Restart the installer with valid user permissions.")
);
return;
}
outFile.write(m_lastPlanJson.toUtf8());
outFile.close();
appendLog(QStringLiteral("Saved installation plan to %1").arg(cfgPath));
emit stateChanged();
const QString helperScript = QStringLiteral("/usr/local/sbin/celestial-install-system");
if (isLiveEnvironment()) {
if (!QFile::exists(helperScript)) {
setFailure(
QStringLiteral("ERR_HELPER_MISSING_0x04"),
QStringLiteral("Live ISO backend helper /usr/local/sbin/celestial-install-system was not found."),
QStringList()
<< QStringLiteral("1. Verify the ISO image checksum (sha256sum) before flashing to USB.")
<< QStringLiteral("2. Alternatively, run 'sudo calamares' in Konsole to use the fallback installer.")
);
return;
}
if (m_process)
m_process->deleteLater();
m_process = new QProcess(this);
connect(m_process, &QProcess::readyReadStandardOutput, this, [this]() {
const QString out = QString::fromUtf8(m_process->readAllStandardOutput()).trimmed();
if (!out.isEmpty()) {
for (const QString &line : out.split(QLatin1Char('\n')))
appendLog(line);
m_stageText = out.split(QLatin1Char('\n')).last();
m_progress = qMin(0.95, m_progress + 0.08);
emit stateChanged();
}
});
connect(m_process, &QProcess::readyReadStandardError, this, [this]() {
const QString err = QString::fromUtf8(m_process->readAllStandardError()).trimmed();
if (!err.isEmpty()) {
for (const QString &line : err.split(QLatin1Char('\n')))
appendLog(QStringLiteral("[STDERR] ") + line);
emit stateChanged();
}
});
connect(m_process, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this,
[this](int exitCode, QProcess::ExitStatus status) {
if (status == QProcess::NormalExit && exitCode == 0) {
m_installing = false;
m_progress = 1.0;
m_complete = true;
m_stageText = QStringLiteral("Celestial OS 1.0 installation complete!");
appendLog(QStringLiteral("[DONE] System installation completed successfully (exit code 0)."));
emit stateChanged();
} else {
const QString code = (status == QProcess::CrashExit)
? QStringLiteral("ERR_INSTALLER_CRASH_SIGSEGV")
: QStringLiteral("ERR_INSTALL_EXIT_%1").arg(exitCode);
setFailure(
code,
QStringLiteral("System installer subprocess failed with exit code %1.").arg(exitCode),
QStringList()
<< QStringLiteral("1. Inspect the full execution log below for the exact failing command.")
<< QStringLiteral("2. Ensure your target drive has at least 20 GB free and is not mounted.")
<< QStringLiteral("3. Click 'Copy Crash Report' and paste it into the Celestial OS issue tracker.")
);
}
});
connect(m_process, &QProcess::errorOccurred, this, [this](QProcess::ProcessError error) {
    if (error != QProcess::FailedToStart) return;
    const QString errStr = m_process ? m_process->errorString() : QStringLiteral("Unknown launch error");
    if (m_process) { m_process->deleteLater(); m_process = nullptr; }
    setFailure(
        QStringLiteral("ERR_PKEXEC_START_0x03"),
        QStringLiteral("Failed to launch pkexec installer backend: %1").arg(errStr),
        QStringList()
            << QStringLiteral("1. Ensure PolicyKit (pkexec) is installed and running in the live environment.")
            << QStringLiteral("2. Try launching the installer from a terminal session.")
    );
});

QProcessEnvironment env = QProcessEnvironment::systemEnvironment();
env.insert(QStringLiteral("CELESTIAL_INSTALL_PASSWORD"), password);
m_process->setProcessEnvironment(env);
appendLog(QStringLiteral("Launching privileged backend: pkexec %1 %2").arg(helperScript, cfgPath));
m_process->start(QStringLiteral("pkexec"), QStringList() << helperScript << cfgPath);
return;
}
appendLog(QStringLiteral("Running in Host Preview Mode (non-destructive simulation)."));
m_simTimer.start();
}

bool SystemInstallerBackend::mokEnabled() const { return m_mokEnabled; }
void SystemInstallerBackend::setMokEnabled(bool enabled) { if (m_mokEnabled == enabled) return; m_mokEnabled = enabled; emit mokChanged(); }
QString SystemInstallerBackend::mokCode() const { return m_mokCode; }
QString SystemInstallerBackend::mokStatus() const { return m_mokStatus; }
void SystemInstallerBackend::regenerateMokCode() { m_mokCode = QString::number(QRandomGenerator::global()->bounded(10000000, 99999999)); m_mokStatus = QStringLiteral("Ready · Valid until next reboot (one-time use)"); emit mokChanged(); }
void SystemInstallerBackend::copyMokCodeToClipboard() const { if (QClipboard *cb = QGuiApplication::clipboard()) cb->setText(m_mokCode); }
bool SystemInstallerBackend::enrollMokNow() { const QStringList cands = { QStringLiteral("/var/lib/shim-signed/mok/MOK.der"), QStringLiteral("/usr/share/raye/MOK.der"), QStringLiteral("/cdrom/EFI/BOOT/MOK.der") }; QString der; for (const QString &c : cands) { if (QFile::exists(c)) { der = c; break; } } if (der.isEmpty()) { m_mokStatus = QStringLiteral("Code %1 staged · Enrolls automatically during SSD/HDD install").arg(m_mokCode); emit mokChanged(); return true; } QProcess p; p.start(QStringLiteral("pkexec"), QStringList() << QStringLiteral("mokutil") << QStringLiteral("--import") << der); if (!p.waitForStarted(1500)) { m_mokStatus = QStringLiteral("Could not launch mokutil — retry from Settings after boot"); emit mokChanged(); return false; } p.write((m_mokCode + QStringLiteral("\n") + m_mokCode + QStringLiteral("\n")).toUtf8()); p.closeWriteChannel(); p.waitForFinished(4000); m_mokStatus = (p.exitStatus() == QProcess::NormalExit && p.exitCode() == 0) ? QStringLiteral("✓ Queued for next reboot! Enter %1 on the blue UEFI MOK screen.").arg(m_mokCode) : QStringLiteral("Code %1 ready · Click Re-Enroll anytime if needed").arg(m_mokCode); emit mokChanged(); return true; }
