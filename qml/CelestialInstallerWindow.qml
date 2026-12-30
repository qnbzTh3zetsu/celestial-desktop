import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: installerRoot
    width: 1060
    height: 690
    minimumWidth: 900
    minimumHeight: 600
    visible: false
    title: "Install Celestial OS 1.0"
    color: "#080612"

    property int stepIndex: 0
    property string langCode: "en"
    property string selectedLanguage: "English (Philippines)"
    property string selectedTimezone: "Philippines — Asia/Manila (UTC+8)"
    property string tzSearchQuery: ""
    property string selectedKeyboard: "English (US)"
    property string partitionMode: "erase"
    property int selectedDiskIndex: 0
    property string fullName: "Celestial User"
    property string userName: "celestial"
    property string hostName: "celestial-pc"
    property string userPassword: ""
    property bool requireLockPassword: true
    property bool copiedReport: false
    property bool mokCopied: false

    readonly property var languages: [
        { code: "en", label: "English (Philippines)", tag: "EN" },
        { code: "tl", label: "Filipino (Pilipinas)", tag: "TL" },
        { code: "es", label: "Español (Latinoamérica)", tag: "ES" },
        { code: "fr", label: "Français (France / CA)", tag: "FR" },
        { code: "de", label: "Deutsch (Deutschland)", tag: "DE" },
        { code: "ja", label: "日本語 (日本)", tag: "JA" },
        { code: "ko", label: "한국어 (대한민국)", tag: "KO" },
        { code: "zh", label: "简体中文 (中国 / 新加坡)", tag: "ZH" },
        { code: "id", label: "Bahasa Indonesia", tag: "ID" },
        { code: "vi", label: "Tiếng Việt (Việt Nam)", tag: "VI" },
        { code: "pt", label: "Português (Brasil)", tag: "PT" },
        { code: "ru", label: "Русский (Россия)", tag: "RU" }
    ]

    readonly property var translations: ({
        "en": {
            welcome: "Welcome to Celestial OS 1.0",
            welcomeSub: "Cosmic Liquid Glass desktop built on the Raye Linux foundation. Choose your language to begin.",
            regionTitle: "Region & Keyboard",
            regionSub: "Select your timezone anywhere in the world and verify your keyboard layout.",
            storageTitle: "Drive & Secure Boot Setup",
            storageSub: "Choose target storage (25 GB minimum) and configure Secure Boot MOK enrollment.",
            accountTitle: "Profile & Lock Screen",
            accountSub: "Create your administrator account and preview your Celestial Lock Screen.",
            summaryTitle: "Ready to Install Celestial OS 1.0",
            doneTitle: "Celestial OS 1.0 Installed",
            back: "‹ Back",
            next: "Continue ›",
            installNow: "Install Celestial OS",
            finish: "Restart / Close",
            s0: "Language", s1: "Region", s2: "Storage & MOK", s3: "Account", s4: "Install"
        },
        "tl": {
            welcome: "Maligayang pagdating sa Celestial OS 1.0",
            welcomeSub: "Cosmic Liquid Glass desktop na gawa sa Raye Linux. Piliin ang iyong wika upang magsimula.",
            regionTitle: "Rehiyon at Keyboard",
            regionSub: "Piliin ang iyong timezone at subukan ang iyong keyboard layout.",
            storageTitle: "Drive at Secure Boot",
            storageSub: "Piliin ang target na drive (25 GB minimum) at Secure Boot MOK code.",
            accountTitle: "Profile at Lock Screen",
            accountSub: "Gumawa ng iyong administrator account at i-preview ang Lock Screen.",
            summaryTitle: "Handa nang I-install ang Celestial OS",
            doneTitle: "Tapos na ang Pag-install",
            back: "‹ Bumalik",
            next: "Magpatuloy ›",
            installNow: "I-install Ngayon",
            finish: "Isara",
            s0: "Wika", s1: "Rehiyon", s2: "Imbakan", s3: "Account", s4: "I-install"
        }
    })

    function tr(key) {
        var pack = translations[langCode] || translations["en"]
        return pack[key] || translations["en"][key] || key
    }

    function resetInstaller() {
        stepIndex = 0
        copiedReport = false
        mokCopied = false
        systemInstallerBackend.refreshSystemInfo()
    }

    // Ambient Cosmic Background
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#090614" }
            GradientStop { position: 0.5; color: "#100B22" }
            GradientStop { position: 1.0; color: "#070510" }
        }

        // Top-left violet nebula glow
        Rectangle {
            width: 460; height: 460; radius: 230
            x: -120; y: -110
            color: "#228B5CF6"
        }
        // Bottom-right mint-cyan nebula glow
        Rectangle {
            width: 420; height: 420; radius: 210
            x: parent.width - 280; y: parent.height - 260
            color: "#1A93E7C4"
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 20

        // LEFT COSMIC GLASS STEPPER RAIL
        Rectangle {
            Layout.preferredWidth: 255
            Layout.fillHeight: true
            radius: 24
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#D4191330" }
                GradientStop { position: 1.0; color: "#E4100C20" }
            }
            border.width: 1
            border.color: "#559D84D8"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 14

                // Brand Header Badge
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        width: 44; height: 44; radius: 14
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#8B5CF6" }
                            GradientStop { position: 1.0; color: "#34D399" }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: "C"
                            color: "#090710"
                            font.pixelSize: 22
                            font.bold: true
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Text { text: "CELESTIAL OS"; color: "#F6F3FF"; font.pixelSize: 16; font.bold: true; font.letterSpacing: 1.4 }
                        Text { text: "SETUP WIZARD · v1.0"; color: "#93E7C4"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 0.8 }
                    }
                }

                // Overall Step Progress Bar
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 5
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Setup Progress"; color: "#A9A2C2"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: Math.round(((installerRoot.stepIndex + 1) / 5) * 100) + "%"; color: "#93E7C4"; font.pixelSize: 10; font.bold: true }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        height: 5
                        radius: 3
                        color: "#2C2246"
                        Rectangle {
                            width: parent.width * ((installerRoot.stepIndex + 1) / 5)
                            height: parent.height
                            radius: 3
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0.0; color: "#8B5CF6" }
                                GradientStop { position: 1.0; color: "#93E7C4" }
                            }
                            Behavior on width { NumberAnimation { duration: 220 } }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#339D84D8" }

                // Step Items
                Repeater {
                    model: [
                        { title: installerRoot.tr("s0"), sub: "Display language" },
                        { title: installerRoot.tr("s1"), sub: "Timezone & keys" },
                        { title: installerRoot.tr("s2"), sub: "Disk & Secure Boot" },
                        { title: installerRoot.tr("s3"), sub: "User & security" },
                        { title: installerRoot.tr("s4"), sub: "Deploy system" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        readonly property bool isCurrent: installerRoot.stepIndex === index
                        readonly property bool isDone: installerRoot.stepIndex > index || systemInstallerBackend.complete

                        Layout.fillWidth: true
                        Layout.preferredHeight: 54
                        radius: 15
                        color: isCurrent ? "#6246327A" : isDone ? "#26233E38" : "transparent"
                        border.width: 1
                        border.color: isCurrent ? "#93E7C4" : isDone ? "#4493E7C4" : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 11

                            Rectangle {
                                width: 28; height: 28; radius: 14
                                color: isDone ? "#34D399" : isCurrent ? "#8B5CF6" : "#251C3C"
                                border.width: 1
                                border.color: isDone || isCurrent ? "#C4B5FD" : "#447B65B0"
                                Text {

anchors.centerIn: parent
text: isDone ? "✓" : String(index + 1)
color: isDone ? "#090710" : "#F6F3FF"
font.pixelSize: 12
font.bold: true
}
}
ColumnLayout {
Layout.fillWidth: true
spacing: 1
Text {
text: modelData.title
color: isCurrent || isDone ? "#FFFFFF" : "#A9A2C2"
font.pixelSize: 13
font.bold: isCurrent
}
Text {
text: modelData.sub
color: isCurrent ? "#93E7C4" : "#7E7799"
font.pixelSize: 10
}
}
}
}
}
Item { Layout.fillHeight: true }
// Hardware Summary Pill
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 68
radius: 14
color: "#381F1838"
border.width: 1
border.color: "#448B73C7"
ColumnLayout {
anchors.fill: parent
anchors.margins: 10
spacing: 3
Text { text: "Session: " + systemInstallerBackend.sessionMode; color: "#93E7C4"; font.pixelSize: 10; font.bold: true }
Text { text: systemInstallerBackend.hardwareSummary; color: "#CFC9E4"; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
Text { text: "Built on Raye Linux Foundation"; color: "#8E87A8"; font.pixelSize: 9 }
}
}
}
}
// RIGHT LIQUID GLASS STAGE PANEL
Rectangle {
Layout.fillWidth: true
Layout.fillHeight: true
radius: 24
gradient: Gradient {
GradientStop { position: 0.0; color: "#CC161128" }
GradientStop { position: 1.0; color: "#DC0E0B1D" }
}
border.width: 1
border.color: "#559D84D8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 26
spacing: 16
StackLayout {
Layout.fillWidth: true
Layout.fillHeight: true
currentIndex: installerRoot.stepIndex
// STEP 0: WELCOME & LANGUAGE CARDS
ColumnLayout {
spacing: 14
Text { text: installerRoot.tr("welcome"); color: "#FFFFFF"; font.pixelSize: 24; font.bold: true }
Text { text: installerRoot.tr("welcomeSub"); color: "#BDB6D6"; font.pixelSize: 13; wrapMode: Text.WordWrap; Layout.fillWidth: true }
GridView {
Layout.fillWidth: true
Layout.fillHeight: true
cellWidth: width / 2
cellHeight: 54
clip: true
model: installerRoot.languages
delegate: Item {
required property var modelData
width: GridView.view.cellWidth
height: GridView.view.cellHeight
readonly property bool selected: installerRoot.langCode === modelData.code
Rectangle {
anchors.fill: parent
anchors.margins: 4
radius: 13
color: selected ? "#5E432F75" : "#3A221A3B"
border.width: 1
border.color: selected ? "#93E7C4" : "#447C66B2"
RowLayout {
anchors.fill: parent
anchors.margins: 10
spacing: 10
Rectangle {
width: 28; height: 24; radius: 7
color: selected ? "#93E7C4" : "#281F42"
Text { anchors.centerIn: parent; text: modelData.tag; color: selected ? "#090710" : "#CFC9E4"; font.pixelSize: 10; font.bold: true }
}
Text { text: modelData.label; color: "#F5F2FF"; font.pixelSize: 13; font.bold: selected; Layout.fillWidth: true }
Text { text: selected ? "●" : ""; color: "#93E7C4"; font.pixelSize: 13 }
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: {
installerRoot.langCode = modelData.code
installerRoot.selectedLanguage = modelData.label
}
}
}
}
}
}
// STEP 1: COUNTRY, TIMEZONE & KEYBOARD
ColumnLayout {
spacing: 12
Text { text: installerRoot.tr("regionTitle"); color: "#FFFFFF"; font.pixelSize: 23; font.bold: true }
Text { text: installerRoot.tr("regionSub"); color: "#BDB6D6"; font.pixelSize: 12 }
TextField {
Layout.fillWidth: true
Layout.preferredHeight: 40
placeholderText: "Search country, region, or city (e.g., Philippines, Tokyo, London, New York)..."
color: "#F3EFFF"
text: installerRoot.tzSearchQuery
onTextChanged: installerRoot.tzSearchQuery = text
background: Rectangle { radius: 12; color: "#4D221A3B"; border.width: 1; border.color: "#669D84D8" }
}
ListView {
Layout.fillWidth: true
Layout.fillHeight: true
clip: true
spacing: 5
model: systemInstallerBackend.searchTimezones(installerRoot.tzSearchQuery)
delegate: Rectangle {
required property string modelData
width: ListView.view.width
height: 38
radius: 11
color: installerRoot.selectedTimezone === modelData ? "#5E432F75" : "#38211938"
border.width: 1
border.color: installerRoot.selectedTimezone === modelData ? "#93E7C4" : "#337C66B2"
RowLayout {
anchors.fill: parent
anchors.margins: 10
Text { text: modelData; color: "#F3EFFF"; font.pixelSize: 12; Layout.fillWidth: true }
Text { text: installerRoot.selectedTimezone === modelData ? "✓ Selected" : ""; color: "#93E7C4"; font.pixelSize: 11; font.bold: true }
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: installerRoot.selectedTimezone = modelData
}
}
}
RowLayout {
Layout.fillWidth: true
spacing: 10
ComboBox {
Layout.preferredWidth: 220
model: ["English (US)", "Filipino", "Spanish", "French", "German", "Japanese", "Korean"]
onCurrentTextChanged: installerRoot.selectedKeyboard = currentText
}
TextField {
Layout.fillWidth: true
placeholderText: "Type here to test your keyboard layout..."
color: "#F3EFFF"
background: Rectangle { radius: 11; color: "#4D221A3B"; border.width: 1; border.color: "#557C66B2" }
}
}
}
// STEP 2: STORAGE (25 GB+ CHECK), PARTITION MAP & SECURE BOOT MOK
ColumnLayout {
spacing: 10
Text { text: installerRoot.tr("storageTitle"); color: "#FFFFFF"; font.pixelSize: 22; font.bold: true }
Text { text: installerRoot.tr("storageSub") + " · Minimum required: 25 GB"; color: "#93E7C4"; font.pixelSize: 12; font.bold: true }
// Visual Partition Layout Bar
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 60
radius: 13
color: "#45231B3E"
border.width: 1
border.color: "#558C73C8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 9
spacing: 5
RowLayout {
Layout.fillWidth: true
Text { text: "Partition Layout Preview"; color: "#F3EFFF"; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
Text { text: installerRoot.partitionMode === "erase" ? "Clean GPT + UEFI" : "Dual-Boot Resize"; color: "#93E7C4"; font.pixelSize: 11; font.bold: true }
}
RowLayout {
Layout.fillWidth: true
Layout.preferredHeight: 16
spacing: 4
Rectangle { Layout.preferredWidth: 74; Layout.fillHeight: true; radius: 5; color: "#5E8BFF"; Text { anchors.centerIn: parent; text: "EFI 1GB"; color: "#090710"; font.pixelSize: 9; font.bold: true } }
Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; radius: 5; color: "#8B5CF6"; Text { anchors.centerIn: parent; text: "Celestial OS System (btrfs / ext4)"; color: "#FFFFFF"; font.pixelSize: 9; font.bold: true } }
Rectangle { Layout.preferredWidth: 84; Layout.fillHeight: true; radius: 5; color: "#93E7C4"; Text { anchors.centerIn: parent; text: "zram Swap"; color: "#090710"; font.pixelSize: 9; font.bold: true } }
}
}
}
// Target Drive Selector
Repeater {
model: systemInstallerBackend.disks
delegate: Rectangle {
required property var modelData
required property int index
Layout.fillWidth: true
Layout.preferredHeight: 42
radius: 12
color: installerRoot.selectedDiskIndex === index ? "#5E432F75" : "#38211938"
border.width: 1
border.color: installerRoot.selectedDiskIndex === index ? "#93E7C4" : "#447C66B2"
RowLayout {
anchors.fill: parent
anchors.margins: 10
Text { text: modelData.label || modelData.device; color: "#F3EFFF"; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true }
Text { text: modelData.size || ""; color: "#93E7C4"; font.pixelSize: 11; font.bold: true }
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: installerRoot.selectedDiskIndex = index
}
}
}
RowLayout {
Layout.fillWidth: true
spacing: 10
Button {
Layout.fillWidth: true
text: installerRoot.partitionMode === "erase" ? "✓ Clean Install (Erase Disk)" : "Clean Install (Erase Disk)"
onClicked: installerRoot.partitionMode = "erase"
}
Button {
Layout.fillWidth: true
text: installerRoot.partitionMode === "alongside" ? "✓ Install Alongside Existing OS" : "Install Alongside Existing OS"
onClicked: installerRoot.partitionMode = "alongside"
}
}
// Secure Boot MOK Generator & First-Time Linux Reassurance Card
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: systemInstallerBackend.mokEnabled ? 158 : 48
radius: 14
color: "#4D2B204D"
border.width: 1
border.color: systemInstallerBackend.mokEnabled ? "#93E7C4" : "#557E67B5"
ColumnLayout {
anchors.fill: parent
anchors.margins: 10
spacing: 6
RowLayout {
Layout.fillWidth: true
Text {
text: "Secure Boot MOK Code (Locked-BIOS / Secure Boot PCs)"
color: "#F3EFFF"
font.pixelSize: 12
font.bold: true
Layout.fillWidth: true
}
Switch {
checked: systemInstallerBackend.mokEnabled
onToggled: systemInstallerBackend.mokEnabled = checked
}
}
RowLayout {
visible: systemInstallerBackend.mokEnabled
Layout.fillWidth: true
spacing: 8
Rectangle {
Layout.preferredWidth: 155
Layout.preferredHeight: 32
radius: 8
color: "#1B1330"
border.width: 1
border.color: "#93E7C4"
Text {
anchors.centerIn: parent
text: systemInstallerBackend.mokCode
color: "#93E7C4"
font.family: "Monospace"
font.pixelSize: 15
font.bold: true
font.letterSpacing: 2
}
}
Button {
text: installerRoot.mokCopied ? "✓ Copied" : "Copy Code"
implicitHeight: 32
onClicked: { systemInstallerBackend.copyMokCodeToClipboard(); installerRoot.mokCopied = true }
}
Button {
text: "New Code"
implicitHeight: 32
onClicked: { installerRoot.mokCopied = false; systemInstallerBackend.regenerateMokCode() }
}
Text {
text: "One-time use on reboot"
color: "#CFC9E4"
font.pixelSize: 11
Layout.fillWidth: true
elide: Text.ElideRight
}
}
Rectangle {
visible: systemInstallerBackend.mokEnabled
Layout.fillWidth: true
Layout.preferredHeight: 64
radius: 9
color: "#3814274A"
border.width: 1
border.color: "#6667A8FF"
ColumnLayout {
anchors.fill: parent
anchors.margins: 7
spacing: 2
Text {
text: "First time on Linux? Don't worry about the blue screen on reboot!"
color: "#93E7C4"
font.pixelSize: 11
font.bold: true
}
Text {
text: "Your Celestial OS desktop is safe. On first reboot, press any key -> Enroll MOK -> Continue -> Yes -> type " + systemInstallerBackend.mokCode + " -> Reboot. Mistyped or skipped? Reboot the USB or re-enroll in Settings."
color: "#E8E6F5"
font.pixelSize: 10
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
}
}
}
}
Item { Layout.fillHeight: true }
}
// STEP 3: ACCOUNT & LIVE LOCK SCREEN PREVIEW
ColumnLayout {
spacing: 12
Text { text: installerRoot.tr("accountTitle"); color: "#FFFFFF"; font.pixelSize: 23; font.bold: true }
Text { text: installerRoot.tr("accountSub"); color: "#BDB6D6"; font.pixelSize: 12 }
RowLayout {
Layout.fillWidth: true
Layout.fillHeight: true
spacing: 16
ColumnLayout {
Layout.fillWidth: true
spacing: 10
TextField {
Layout.fillWidth: true
placeholderText: "Full Name"
text: installerRoot.fullName
color: "#F3EFFF"
onTextChanged: installerRoot.fullName = text
background: Rectangle { radius: 11; color: "#4D221A3B"; border.width: 1; border.color: "#557C66B2" }
}
TextField {
Layout.fillWidth: true
placeholderText: "Username (lowercase, no spaces)"
text: installerRoot.userName
color: "#F3EFFF"
onTextChanged: installerRoot.userName = text
background: Rectangle { radius: 11; color: "#4D221A3B"; border.width: 1; border.color: "#557C66B2" }
}
TextField {
Layout.fillWidth: true
placeholderText: "Computer Hostname"
text: installerRoot.hostName
color: "#F3EFFF"
onTextChanged: installerRoot.hostName = text
background: Rectangle { radius: 11; color: "#4D221A3B"; border.width: 1; border.color: "#557C66B2" }
}
TextField {
Layout.fillWidth: true
placeholderText: "Password (used for Login & Lock Screen)"
echoMode: TextInput.Password
text: installerRoot.userPassword
color: "#F3EFFF"
onTextChanged: installerRoot.userPassword = text
background: Rectangle { radius: 11; color: "#4D221A3B"; border.width: 1; border.color: "#557C66B2" }
}
CheckBox {
checked: installerRoot.requireLockPassword
text: "Require password on Celestial Lock Screen (Meta+L)"
onCheckedChanged: installerRoot.requireLockPassword = checked
}
}
// Live Mini Celestial Lock Screen Preview Card
Rectangle {
Layout.preferredWidth: 255
Layout.fillHeight: true
radius: 18
gradient: Gradient {
GradientStop { position: 0.0; color: "#1B1236" }
GradientStop { position: 1.0; color: "#0D091C" }
}
border.width: 1
border.color: "#6693E7C4"
ColumnLayout {
anchors.centerIn: parent
spacing: 8
Text { text: "LOCK SCREEN PREVIEW"; color: "#93E7C4"; font.pixelSize: 9; font.bold: true; Layout.alignment: Qt.AlignHCenter }
Rectangle {
width: 56; height: 56; radius: 28
Layout.alignment: Qt.AlignHCenter
color: "#4E3785"
border.width: 1; border.color: "#93E7C4"
Text {
anchors.centerIn: parent
text: installerRoot.fullName.length > 0 ? installerRoot.fullName.charAt(0).toUpperCase() : "C"
color: "#FFFFFF"; font.pixelSize: 22; font.bold: true
}
}
Text { text: installerRoot.fullName || "Celestial User"; color: "#FFFFFF"; font.pixelSize: 14; font.bold: true; Layout.alignment: Qt.AlignHCenter }
Text { text: "@" + (installerRoot.userName || "celestial"); color: "#A9A2C2"; font.pixelSize: 11; Layout.alignment: Qt.AlignHCenter }
Rectangle {
width: 170; height: 28; radius: 9
Layout.alignment: Qt.AlignHCenter
color: "#38261C46"; border.width: 1; border.color: "#558B73C7"
Text { anchors.centerIn: parent; text: installerRoot.requireLockPassword ? "••••••••  [Unlock]" : "Click to Unlock"; color: "#CFC9E4"; font.pixelSize: 10 }
}
}
}
}
}
// STEP 4: SUMMARY, INSTALL PROGRESS & DIAGNOSTICS
ColumnLayout {
spacing: 12
Text {
text: systemInstallerBackend.complete ? installerRoot.tr("doneTitle") : installerRoot.tr("summaryTitle")
color: "#FFFFFF"
font.pixelSize: 23
font.bold: true
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 168
radius: 15
color: "#45231B3E"
border.width: 1
border.color: "#558C73C8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 14
spacing: 5
Text { text: "Language & Timezone: " + installerRoot.selectedLanguage + " · " + installerRoot.selectedTimezone; color: "#F3EFFF"; font.pixelSize: 12 }
Text { text: "Storage Mode: " + (installerRoot.partitionMode === "erase" ? "Clean Install (Erase Disk)" : "Install Alongside") + " (" + (systemInstallerBackend.disks[installerRoot.selectedDiskIndex] ? systemInstallerBackend.disks[installerRoot.selectedDiskIndex].device : "/dev/sda") + ")"; color: "#F3EFFF"; font.pixelSize: 12 }
Text { text: "Administrator Account: " + installerRoot.fullName + " (" + installerRoot.userName + "@" + installerRoot.hostName + ")"; color: "#F3EFFF"; font.pixelSize: 12 }
Text { text: "Secure Boot MOK Code: " + (systemInstallerBackend.mokEnabled ? systemInstallerBackend.mokCode + " (Ready for first reboot)" : "Disabled"); color: "#93E7C4"; font.pixelSize: 12; font.bold: true }
Text { text: "Foundation Credits: Built on Raye Linux — special thanks to Raye Linux & the Raye Linux Team."; color: "#A9A2C2"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
}
}
// Progress Bar
ColumnLayout {
visible: systemInstallerBackend.installing || systemInstallerBackend.complete
Layout.fillWidth: true
spacing: 6
Text { text: systemInstallerBackend.stageText; color: "#93E7C4"; font.pixelSize: 12; font.bold: true }
ProgressBar {
Layout.fillWidth: true
value: systemInstallerBackend.progress
}
}
// Error & Crash Troubleshooting Card (Only shown if an error occurs)
Rectangle {
visible: systemInstallerBackend.hasError
Layout.fillWidth: true
Layout.fillHeight: true
radius: 14
color: "#583B1626"
border.width: 1
border.color: "#FF7A9E"
ColumnLayout {
anchors.fill: parent
anchors.margins: 12
spacing: 6
RowLayout {
Layout.fillWidth: true
Text { text: "Installation Issue (" + systemInstallerBackend.errorCode + ")"; color: "#FF9BB8"; font.pixelSize: 13; font.bold: true; Layout.fillWidth: true }
Button {
text: installerRoot.copiedReport ? "✓ Report Copied" : "Copy Error Report"
onClicked: { systemInstallerBackend.copyReportToClipboard(); installerRoot.copiedReport = true }
}
}
Text { text: systemInstallerBackend.errorMessage; color: "#FFE8F0"; font.pixelSize: 12; wrapMode: Text.WordWrap; Layout.fillWidth: true }
Repeater {
model: systemInstallerBackend.troubleshootingTips
delegate: Text { required property string modelData; text: modelData; color: "#FFD0DF"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
}
}
}
Item { Layout.fillHeight: true }
}
}
// BOTTOM NAVIGATION BAR
RowLayout {
Layout.fillWidth: true
spacing: 12
Button {
text: "Cancel"
enabled: !systemInstallerBackend.installing
onClicked: installerRoot.close()
}
Item { Layout.fillWidth: true }
Button {
visible: installerRoot.stepIndex > 0 && !systemInstallerBackend.complete
enabled: !systemInstallerBackend.installing
text: installerRoot.tr("back")
onClicked: installerRoot.stepIndex -= 1
}
Button {
visible: installerRoot.stepIndex < 4
text: installerRoot.tr("next")
onClicked: installerRoot.stepIndex += 1
}
Button {
visible: installerRoot.stepIndex === 4 && !systemInstallerBackend.complete
enabled: !systemInstallerBackend.installing
text: installerRoot.tr("installNow")
onClicked: {
var dev = systemInstallerBackend.disks[installerRoot.selectedDiskIndex]
? systemInstallerBackend.disks[installerRoot.selectedDiskIndex].device
: "/dev/sda"
systemInstallerBackend.startInstallation(
installerRoot.langCode,
installerRoot.selectedTimezone,
installerRoot.selectedKeyboard,
dev,
installerRoot.partitionMode,
installerRoot.fullName,
installerRoot.userName,
installerRoot.hostName,
installerRoot.userPassword,
installerRoot.requireLockPassword
)
}
}
Button {
visible: systemInstallerBackend.complete
text: installerRoot.tr("finish")
onClicked: installerRoot.close()
}
}
}
}
}
}
