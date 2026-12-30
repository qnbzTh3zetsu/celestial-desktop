import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

ApplicationWindow {
    id: settingsWindow

    property int currentPage: 0
    property string searchQuery: ""
    property string selectedWifiSSID: ""
    property url securityScanPath: ""
    property bool btManualScanning: false
    property string selectedPowerMode: "Balanced"
    property string selectedThemeMode: systemSettingsBackend.themeMode
    property string langCode: "en"

    readonly property var categories: [
        { id: 0,  title: "System",               subtitle: "Storage, updates & hardware",      icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-monitor.svg",       keywords: "system storage disk volume updates cpu hardware" },
        { id: 1,  title: "Appearance",           subtitle: "Liquid glass, accents & style",    icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-settings.svg",      keywords: "appearance theme dark cosmic purple mint glass" },
        { id: 2,  title: "Network & Internet",   subtitle: "Wi-Fi & wireless connections",     icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-wifi.svg",          keywords: "network internet wifi wireless ssid password" },
        { id: 3,  title: "Bluetooth & Devices",  subtitle: "Pair & manage peripherals",        icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-bluetooth.svg",     keywords: "bluetooth devices pair audio headphones mouse" },
        { id: 4,  title: "Notifications",        subtitle: "Do Not Disturb & alerts",          icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-notifications.svg", keywords: "notifications do not disturb dnd alerts history" },
        { id: 5,  title: "Sound",                subtitle: "Output, input & alert volume",     icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-settings.svg",      keywords: "sound audio volume speaker microphone output" },
        { id: 6,  title: "Display",              subtitle: "GPU, resolution & night light",    icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-monitor.svg",       keywords: "display gpu graphics resolution scale brightness" },
        { id: 7,  title: "Power & Battery",      subtitle: "Energy modes & screen sleep",      icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-monitor.svg",       keywords: "power battery performance balanced saver sleep" },
        { id: 8,  title: "Privacy & Security",   subtitle: "ClamAV scanner & permissions",     icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-security.svg",      keywords: "privacy security clamav antivirus scan permissions" },
        { id: 9,  title: "Users & Accounts",     subtitle: "Local profile & session info",     icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-home.svg",          keywords: "users accounts profile password session" },
        { id: 10, title: "Applications",         subtitle: "Celestial Store & default apps",   icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-store.svg",         keywords: "applications apps store firefox konsole default" },
        { id: 11, title: "About Celestial OS",   subtitle: "OS version, CPU & system specs",   icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-home.svg",          keywords: "about celestial os raye linux version specs" }
    ]

    function filteredCategories() {
        var q = searchQuery.trim().toLowerCase()
        if (q.length === 0)
            return categories
        var out = []
        for (var i = 0; i < categories.length; i++) {
            var item = categories[i]
            if (item.title.toLowerCase().indexOf(q) !== -1
                    || item.subtitle.toLowerCase().indexOf(q) !== -1
                    || item.keywords.indexOf(q) !== -1) {
                out.push(item)
            }
        }
        return out
    }

    function btSavedDevices() {
        var list = bluetoothManager.devices || []
        var out = []
        for (var i = 0; i < list.length; i++) {
            if (list[i].paired)
                out.push(list[i])
        }
        return out
    }

    function btNearbyDevices() {
        var list = bluetoothManager.devices || []
        var out = []
        for (var i = 0; i < list.length; i++) {
            if (!list[i].paired)
                out.push(list[i])
        }
        return out
    }

    onVisibleChanged: {
        if (!visible && btManualScanning) {
            bluetoothManager.stopDiscovery()
            btManualScanning = false
        }
    }

    visible: true
    width: 1080
    height: 700
    minimumWidth: 880
    minimumHeight: 580

    title: "Celestial Settings"
    color: "#090710"

    // Ambient Cosmic Gradient Backdrop
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#120C24" }
            GradientStop { position: 0.5; color: "#0B0818" }
            GradientStop { position: 1.0; color: "#070510" }
        }

        // Subtle Cosmic Glow Orbs
        Rectangle {
            width: 420
            height: 420
            radius: 210
            x: -110
            y: -90
            color: "#1E6D4AFF"
        }
        Rectangle {
            width: 360
            height: 360
            radius: 180
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: -80
            anchors.bottomMargin: -80
            color: "#1493E7C4"
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 14

        // LIQUID GLASS SIDEBAR
        Rectangle {
            Layout.preferredWidth: 265
            Layout.fillHeight: true
            radius: 22
            clip: true
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#D61D1734" }
                GradientStop { position: 1.0; color: "#C8120E22" }
            }
            border.width: 1
            border.color: "#559D84D8"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // Brand Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 11
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#6E4BB8" }
                            GradientStop { position: 1.0; color: "#3A2866" }
                        }
                        border.width: 1
                        border.color: "#93E7C4"

                        Text {
                            anchors.centerIn: parent
                            text: "✦"
                            color: "#93E7C4"
                            font.pixelSize: 18
                            font.bold: true
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            text: "CELESTIAL"
                            color: "#F3EFFF"
                            font.pixelSize: 16
                            font.bold: true
                            font.letterSpacing: 1.2
                        }
                        Text {
                            text: "SYSTEM SETTINGS"
                            color: "#93E7C4"
                            font.pixelSize: 10
                            font.bold: true
                            font.letterSpacing: 0.8
                        }
                    }
                }

                // Search Bar
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    radius: 11
                    color: "#452A2147"
                    border.width: 1
                    border.color: searchField.activeFocus ? "#93E7C4" : "#55826BB8"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 8
                        spacing: 6

                        Text {
                            text: "⌕"
                            color: "#93E7C4"
                            font.pixelSize: 15
                        }

                        TextField {
                            id: searchField
                            Layout.fillWidth: true
                            placeholderText: "Search settings…"
                            placeholderTextColor: "#8A83A3"
                            color: "#F1ECFF"
                            font.pixelSize: 12
                            background: Item {}
                            onTextChanged: settingsWindow.searchQuery = text
                        }

                        Button {
                            visible: settingsWindow.searchQuery.length > 0
                            text: "×"
                            implicitWidth: 22
                            implicitHeight: 22
                            background: Rectangle {
                                radius: 11
                                color: "#40FFFFFF"
                            }
                            contentItem: Text {
                                text: "×"
                                color: "#F1ECFF"
                                font.pixelSize: 12
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: {
                                searchField.text = ""
                                settingsWindow.searchQuery = ""
                            }
                        }
                    }
                }

                // Category List

ListView {
id: navListView
Layout.fillWidth: true
Layout.fillHeight: true
clip: true
spacing: 4
model: settingsWindow.filteredCategories()
delegate: Rectangle {
id: navItem
required property var modelData
readonly property bool isSelected: settingsWindow.currentPage === modelData.id
width: ListView.view.width
height: 40
radius: 11
color: isSelected
? "#5E453276"
: navMouse.containsMouse ? "#38342559" : "transparent"
border.width: 1
border.color: isSelected ? "#8593E7C4" : "transparent"
Behavior on color { ColorAnimation { duration: 140 } }
RowLayout {
anchors.fill: parent
anchors.leftMargin: 8
anchors.rightMargin: 10
spacing: 10
// Mint-green active pill bar
Rectangle {
width: 3
height: 18
radius: 2
color: navItem.isSelected ? "#93E7C4" : "transparent"
}
Rectangle {
width: 26
height: 26
radius: 8
color: navItem.isSelected ? "#3393E7C4" : "#35312352"
border.width: 1
border.color: navItem.isSelected ? "#6693E7C4" : "#357B65B0"
Image {
anchors.centerIn: parent
width: 15
height: 15
source: navItem.modelData.icon
fillMode: Image.PreserveAspectFit
}
}
Text {
Layout.fillWidth: true
text: navItem.modelData.title
color: navItem.isSelected ? "#F5F2FF" : "#CFC9E4"
font.pixelSize: 13
font.bold: navItem.isSelected
elide: Text.ElideRight
}
}
MouseArea {
id: navMouse
anchors.fill: parent
hoverEnabled: true
cursorShape: Qt.PointingHandCursor
onClicked: settingsWindow.currentPage = navItem.modelData.id
}
}
}
// Sidebar Footer Card
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 44
radius: 12
color: "#38291F46"
border.width: 1
border.color: "#447A65AC"
RowLayout {
anchors.fill: parent
anchors.margins: 10
spacing: 8
Rectangle {
width: 8
height: 8
radius: 4
color: "#93E7C4"
}
ColumnLayout {
Layout.fillWidth: true
spacing: 0
Text {
text: "Celestial OS 1.0"
color: "#E8E6F5"
font.pixelSize: 11
font.bold: true
}
Text {
text: "Celestial OS · Liquid Glass"
color: "#938CA8"
font.pixelSize: 10
}
}
}
}
}
}
// MAIN CONTENT GLASS SURFACE
Rectangle {
Layout.fillWidth: true
Layout.fillHeight: true
radius: 22
clip: true
gradient: Gradient {
GradientStop { position: 0.0; color: "#C8161128" }
GradientStop { position: 1.0; color: "#D80E0B1C" }
}
border.width: 1
border.color: "#488871C2"
StackLayout {
anchors.fill: parent
anchors.margins: 26
currentIndex: settingsWindow.currentPage
// =========================================================
// 0. SYSTEM (Storage & System Updates)
// =========================================================
ScrollView {
clip: true
contentWidth: availableWidth
ColumnLayout {
width: parent.width
spacing: 16
RowLayout {
Layout.fillWidth: true
ColumnLayout {
Layout.fillWidth: true
spacing: 3
Text {
text: "System"
color: "#F3EFFF"
font.pixelSize: 28
font.bold: true
}
Text {
text: "Storage volumes, hardware telemetry & system updates"
color: "#A9A2C2"
font.pixelSize: 13
}
}
Button {
id: sysCheckUpdateBtn
text: systemUpdateManager.checking ? "Checking…" : "Check for updates"
enabled: !systemUpdateManager.busy
leftPadding: 14
rightPadding: 14
implicitHeight: 36
onClicked: systemUpdateManager.checkForUpdates()
background: Rectangle {
radius: 10
color: sysCheckUpdateBtn.enabled ? "#3A6E5C" : "#2D2842"
border.width: 1
border.color: sysCheckUpdateBtn.enabled ? "#93E7C4" : "#4A4366"
}
contentItem: Text {
text: sysCheckUpdateBtn.text
color: sysCheckUpdateBtn.enabled ? "#E9FFF5" : "#7B7494"
font.pixelSize: 12
font.bold: true
horizontalAlignment: Text.AlignHCenter
verticalAlignment: Text.AlignVCenter
}
}
}
// System Updates Card
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 96
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#5C836CB8"
RowLayout {
anchors.fill: parent
anchors.margins: 16
spacing: 14
ColumnLayout {
Layout.fillWidth: true
spacing: 4
Text {
text: "System Updates"
color: "#F3EFFF"
font.pixelSize: 15
font.bold: true
}
Text {
text: systemUpdateManager.status
color: "#93E7C4"
font.pixelSize: 12
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
Text {
text: "Last checked: " + systemUpdateManager.lastChecked
color: "#9B94B5"
font.pixelSize: 11
}
}
RowLayout {
spacing: 8
Button {
text: systemUpdateManager.busy ? "Working…" : "Download"
enabled: !systemUpdateManager.busy && systemUpdateManager.updates.length > 0
onClicked: systemUpdateManager.downloadUpdates()
}
Button {
text: systemUpdateManager.busy ? "Working…" : "Install"
enabled: !systemUpdateManager.busy && systemUpdateManager.updates.length > 0
onClicked: systemUpdateManager.installUpdates()
}
}
}
}
// Available Updates List (if any)
Repeater {
model: systemUpdateManager.updates
delegate: Rectangle {
required property var modelData
Layout.fillWidth: true
Layout.preferredHeight: 56
radius: 12
color: "#44251D3E"
border.width: 1
border.color: "#457B65B0"
ColumnLayout {
anchors.fill: parent
anchors.margins: 12
spacing: 2
Text {
text: modelData.name
color: "#F1ECFF"
font.pixelSize: 13
font.bold: true
}
Text {
text: modelData.detail
color: "#A9A2C2"
font.pixelSize: 11
elide: Text.ElideRight
}
}
}
}
Text {
text: "Storage Volumes"
color: "#F3EFFF"
font.pixelSize: 17
font.bold: true
}
Repeater {
model: systemMonitor.storageVolumes
delegate: Rectangle {
required property var modelData
Layout.fillWidth: true
Layout.preferredHeight: 112
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#5C836CB8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 16
spacing: 8
RowLayout {
Layout.fillWidth: true
Text {
text: modelData.device || "Storage device"
color: "#F3EFFF"
font.pixelSize: 14
font.bold: true
Layout.fillWidth: true
}
Text {
text: modelData.totalBytes > 0
? Math.round((modelData.usedBytes / modelData.totalBytes) * 100) + "% used"
: "Mounted"
color: "#93E7C4"
font.pixelSize: 12
font.bold: true
}
}
Text {
text: modelData.mountPoints.join(", ")
color: "#A9A2C2"
font.pixelSize: 11
}
Rectangle {
Layout.fillWidth: true
height: 8
radius: 4
color: "#2C2447"
Rectangle {
width: parent.width * (modelData.totalBytes > 0 ? modelData.usedBytes / modelData.totalBytes : 0)
height: parent.height
radius: 4
color: "#93E7C4"
}
}
}
}
}
}
}
// =========================================================
// 1. APPEARANCE
// =========================================================
ScrollView {
clip: true
contentWidth: availableWidth
ColumnLayout {
width: parent.width
spacing: 16
ColumnLayout {
spacing: 3
Text {
text: "Appearance"
color: "#F3EFFF"
font.pixelSize: 28
font.bold: true
}
Text {
text: "Customize Celestial OS Liquid Glass surfaces and cosmic accents"
color: "#A9A2C2"
font.pixelSize: 13
}
}
RowLayout {
Layout.fillWidth: true
spacing: 12
Repeater {
model: [
{ name: "Cosmic Liquid Glass", desc: "Deep midnight purple with translucent blur & mint glow", top: "#2E2152", bottom: "#130E26" },
{ name: "Nebula Dusk",         desc: "Rich violet dusk surfaces with soft lavender borders",   top: "#3C255E", bottom: "#18102C" },
{ name: "Void Obsidian",       desc: "Ultra-dark high-contrast space surface",                top: "#1A162B", bottom: "#090710" }
]
delegate: Rectangle {
required property var modelData
readonly property bool active: settingsWindow.selectedThemeMode === modelData.name
Layout.fillWidth: true
Layout.preferredHeight: 145
radius: 16
gradient: Gradient {
GradientStop { position: 0.0; color: modelData.top }
GradientStop { position: 1.0; color: modelData.bottom }
}
border.width: active ? 2 : 1
border.color: active ? "#93E7C4" : "#5C836CB8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 14
spacing: 6
RowLayout {
Layout.fillWidth: true
Text {
text: modelData.name
color: "#F3EFFF"
font.pixelSize: 14
font.bold: true
Layout.fillWidth: true
}
Rectangle {
width: 14
height: 14
radius: 7
color: active ? "#93E7C4" : "transparent"
border.width: 1
border.color: "#93E7C4"
}
}
Text {
text: modelData.desc
color: "#B9B2D1"
font.pixelSize: 11
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
Item { Layout.fillHeight: true }
Text {
text: active ? "Active Style" : "Click to preview"
color: active ? "#93E7C4" : "#8F88A8"
font.pixelSize: 11
font.bold: active
}
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: { settingsWindow.selectedThemeMode = modelData.name; systemSettingsBackend.themeMode = modelData.name }
}
}
}
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 74
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#5C836CB8"
RowLayout {
anchors.fill: parent
anchors.margins: 16
ColumnLayout {
Layout.fillWidth: true
spacing: 2
Text { text: "Translucent Liquid Glass Panels"; color: "#F3EFFF"; font.pixelSize: 14; font.bold: true }
Text { text: "Enable layered cosmic depth and soft mint focus rings"; color: "#A9A2C2"; font.pixelSize: 12 }
}
Switch { checked: true }
}
}
}
}
// =========================================================
// 2. NETWORK & INTERNET (Wi-Fi)
// =========================================================
ColumnLayout {
spacing: 14
RowLayout {
Layout.fillWidth: true
ColumnLayout {
Layout.fillWidth: true
spacing: 3
Text {
text: "Network & Internet"
color: "#F3EFFF"
font.pixelSize: 28
font.bold: true
}
Text {
text: wifiManager.wifiEnabled
? (wifiManager.connectedNetwork.length > 0
? "Connected to " + wifiManager.connectedNetwork
: "Wi-Fi is on · Ready to connect")
: "Wi-Fi is currently turned off"
color: wifiManager.connectedNetwork.length > 0 ? "#93E7C4" : "#A9A2C2"
font.pixelSize: 13
}
}
Button {
text: "Refresh"
implicitHeight: 34
leftPadding: 14
rightPadding: 14
onClicked: wifiManager.refresh()
}
Switch {
checked: wifiManager.wifiEnabled
onToggled: wifiManager.setWifiEnabled(checked)
}
}
Text {
text: "Available Wi-Fi Networks"
color: "#F3EFFF"
font.pixelSize: 16
font.bold: true
}
ListView {
Layout.fillWidth: true
Layout.fillHeight: true
clip: true
spacing: 8
model: wifiManager.availableNetworks
delegate: Rectangle {
required property var modelData
readonly property bool isConnected: modelData.name === wifiManager.connectedNetwork
width: ListView.view.width
height: 64
radius: 14
color: isConnected ? "#4D34665A" : "#52281F45"
border.width: 1
border.color: isConnected ? "#93E7C4" : "#5C836CB8"
RowLayout {
anchors.fill: parent
anchors.margins: 14
spacing: 12
// Upright 4-bar signal indicator
Item {
Layout.preferredWidth: 22
Layout.preferredHeight: 20
Row {
anchors.bottom: parent.bottom
spacing: 2
Repeater {
model: 4
delegate: Rectangle {
required property int index
anchors.bottom: parent.bottom
width: 3
height: 5 + index * 4
radius: 1
color: index * 25 < modelData.strength
? (isConnected ? "#93E7C4" : "#CDBDFF")
: "#4D4569"
}
}
}
}
ColumnLayout {
Layout.fillWidth: true
spacing: 2
Text {
text: modelData.name
color: "#F3EFFF"
font.pixelSize: 14
font.bold: true
}
Text {
text: (isConnected ? "Connected · " : "") + "Signal: " + modelData.strength + "%"
color: isConnected ? "#93E7C4" : "#A9A2C2"
font.pixelSize: 12
}
}
Text {
text: isConnected ? "Active" : "Connect ›"
color: isConnected ? "#93E7C4" : "#CDBDFF"
font.pixelSize: 12
font.bold: isConnected
}
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: {
settingsWindow.selectedWifiSSID = modelData.name
wifiPasswordDialog.open()
}
}
}
Text {
anchors.centerIn: parent
visible: wifiManager.availableNetworks.length === 0
text: "No networks found."
color: "#A9A2C2"
}
}
}
// =========================================================
// 3. BLUETOOTH & DEVICES (Manual Scan Only)
// =========================================================
ColumnLayout {
spacing: 14
RowLayout {
Layout.fillWidth: true
spacing: 12
ColumnLayout {
Layout.fillWidth: true
spacing: 3
Text {
text: "Bluetooth & Devices"
color: "#F3EFFF"
font.pixelSize: 28
font.bold: true
}
Text {
text: bluetoothManager.bluetoothEnabled
? "Manage saved devices or search for nearby hardware"
: "Bluetooth is currently disabled"
color: "#A9A2C2"
font.pixelSize: 13
}
}
Button {
id: settingsBtSearchBtn
text: settingsWindow.btManualScanning ? "Stop searching" : "Search for nearby devices"
implicitHeight: 36
leftPadding: 14
rightPadding: 14
enabled: bluetoothManager.bluetoothEnabled
onClicked: {
if (settingsWindow.btManualScanning) {
settingsWindow.btManualScanning = false
bluetoothManager.stopDiscovery()
} else {
settingsWindow.btManualScanning = true
bluetoothManager.startDiscovery()
}
}
background: Rectangle {
radius: 10
color: settingsBtSearchBtn.enabled ? "#3A6E5C" : "#2D2842"
border.width: 1
border.color: settingsBtSearchBtn.enabled ? "#93E7C4" : "#4A4366"
}
contentItem: Text {
text: settingsBtSearchBtn.text
color: settingsBtSearchBtn.enabled ? "#E9FFF5" : "#7B7494"
font.pixelSize: 12
font.bold: true
horizontalAlignment: Text.AlignHCenter
verticalAlignment: Text.AlignVCenter
}
}
Switch {
checked: bluetoothManager.bluetoothEnabled
onToggled: {
if (!checked && settingsWindow.btManualScanning) {
settingsWindow.btManualScanning = false
bluetoothManager.stopDiscovery()
}
bluetoothManager.setBluetoothEnabled(checked)
}
}
}
Text {
text: "Paired Devices"
color: "#F3EFFF"
font.pixelSize: 16
font.bold: true
}
ListView {
id: settingsSavedBtList
Layout.fillWidth: true
Layout.preferredHeight: count > 0 ? Math.min(count * 84, 210) : 44
clip: true
spacing: 8
model: settingsWindow.btSavedDevices()
delegate: Rectangle {
required property var modelData
width: ListView.view.width
height: 76
radius: 14
color: modelData.connected ? "#4D34665A" : "#52281F45"
border.width: 1
border.color: modelData.connected ? "#93E7C4" : "#5C836CB8"
RowLayout {
anchors.fill: parent
anchors.margins: 14
spacing: 12
ColumnLayout {
Layout.fillWidth: true
spacing: 3
Text {
text: modelData.name || "Unknown device"
color: "#F3EFFF"
font.pixelSize: 14
font.bold: true
}
Text {
text: modelData.connected ? "Connected" : "Paired · Disconnected"
color: modelData.connected ? "#93E7C4" : "#A9A2C2"
font.pixelSize: 12
}
}
Button {
visible: !modelData.connected
text: "Connect"
implicitHeight: 32
leftPadding: 14
rightPadding: 14
onClicked: bluetoothManager.connectDevice(modelData.path)
}
Button {
visible: modelData.connected
text: "Disconnect"
implicitHeight: 32
leftPadding: 14
rightPadding: 14
onClicked: bluetoothManager.disconnectDevice(modelData.path)
}
Button {
text: "Forget"
implicitHeight: 32
leftPadding: 14
rightPadding: 14
onClicked: bluetoothManager.forgetDevice(modelData.path)
}
}
}
Text {
anchors.centerIn: parent
visible: settingsSavedBtList.count === 0
text: "No paired devices yet."
color: "#A9A2C2"
font.pixelSize: 12
}
}
Text {
visible: settingsWindow.btManualScanning
text: "Nearby Available Devices"
color: "#93E7C4"
font.pixelSize: 16
font.bold: true
}
ListView {
id: settingsNearbyBtList
visible: settingsWindow.btManualScanning
Layout.fillWidth: true
Layout.fillHeight: true
clip: true
spacing: 8
model: settingsWindow.btManualScanning ? settingsWindow.btNearbyDevices() : []
delegate: Rectangle {
required property var modelData
width: ListView.view.width
height: 68
radius: 14
color: "#52281F45"
border.width: 1
border.color: "#5C836CB8"
RowLayout {
anchors.fill: parent
anchors.margins: 14
spacing: 12
ColumnLayout {
Layout.fillWidth: true
spacing: 2
Text {
text: modelData.name || "Unknown device"
color: "#F3EFFF"
font.pixelSize: 14
font.bold: true
}
Text {
text: "Available to pair"
color: "#A9A2C2"
font.pixelSize: 11
}
}
Button {
text: "Pair"
implicitHeight: 32
leftPadding: 16
rightPadding: 16
onClicked: bluetoothManager.pairDevice(modelData.path)
}
}
}
Text {
anchors.centerIn: parent
visible: settingsNearbyBtList.count === 0
text: "Searching for nearby Bluetooth devices…"
color: "#A9A2C2"
font.pixelSize: 12
}
}
Item {
visible: !settingsWindow.btManualScanning
Layout.fillHeight: true
}
}
// =========================================================
// 4. NOTIFICATIONS
// =========================================================
ColumnLayout {
spacing: 16
ColumnLayout {
spacing: 3
Text {
text: "Notifications"
color: "#F3EFFF"
font.pixelSize: 28
font.bold: true
}
Text {
text: "Control Do Not Disturb, banners and notification history"
color: "#A9A2C2"
font.pixelSize: 13
}
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 74
radius: 16
color: notificationManager.doNotDisturb ? "#4D34665A" : "#52281F45"
border.width: 1
border.color: notificationManager.doNotDisturb ? "#93E7C4" : "#5C836CB8"
RowLayout {
anchors.fill: parent
anchors.margins: 16
ColumnLayout {
Layout.fillWidth: true
spacing: 2
Text { text: "Do Not Disturb"; color: "#F3EFFF"; font.pixelSize: 15; font.bold: true }
Text { text: "Silence incoming desktop notification popups"; color: "#A9A2C2"; font.pixelSize: 12 }
}
Switch {
checked: notificationManager.doNotDisturb
onToggled: notificationManager.setDoNotDisturb(checked)
}
}
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 74
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#5C836CB8"
RowLayout {
anchors.fill: parent
anchors.margins: 16
spacing: 10
ColumnLayout {
Layout.fillWidth: true
spacing: 2
Text {
text: "Notification History (" + notificationManager.notifications.length + " total · " + notificationManager.unreadCount + " unread)"
color: "#F3EFFF"
font.pixelSize: 14
font.bold: true
}
Text { text: "Manage stored notifications in Notification Center"; color: "#A9A2C2"; font.pixelSize: 12 }
}
Button {
text: "Mark All Read"
enabled: notificationManager.unreadCount > 0
onClicked: notificationManager.markAllRead()
}
Button {
text: "Clear History"
enabled: notificationManager.notifications.length > 0
onClicked: notificationManager.clearAll()
}
}
}
Item { Layout.fillHeight: true }
}
// =========================================================
// 5. SOUND
// =========================================================
ColumnLayout {
spacing: 16
ColumnLayout {
spacing: 3
Text { text: "Sound"; color: "#F3EFFF"; font.pixelSize: 28; font.bold: true }
Text { text: "Audio output levels, input microphone & system alerts"; color: "#A9A2C2"; font.pixelSize: 13 }
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 90
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#5C836CB8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 16
spacing: 8
RowLayout {
Layout.fillWidth: true
Text { text: "Master Output Volume"; color: "#F3EFFF"; font.pixelSize: 14; font.bold: true; Layout.fillWidth: true }
Text { text: Math.round(outputSlider.value) + "%"; color: "#93E7C4"; font.pixelSize: 12; font.bold: true }
}
Slider {
id: outputSlider
Layout.fillWidth: true
from: 0
to: 100
value: systemSettingsBackend.outputVolume; onMoved: systemSettingsBackend.outputVolume = Math.round(value)
}
}
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 90
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#5C836CB8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 16
spacing: 8
RowLayout {
Layout.fillWidth: true
Text { text: "Input Microphone Level"; color: "#F3EFFF"; font.pixelSize: 14; font.bold: true; Layout.fillWidth: true }
Text { text: Math.round(inputSlider.value) + "%"; color: "#93E7C4"; font.pixelSize: 12; font.bold: true }
}
Slider {
id: inputSlider
Layout.fillWidth: true
from: 0
to: 100
value: systemSettingsBackend.inputVolume; onMoved: systemSettingsBackend.inputVolume = Math.round(value)
}
}
}
Item { Layout.fillHeight: true }
}
// =========================================================
// 6. DISPLAY (Graphics & Screen)
// =========================================================
ColumnLayout {
spacing: 16
ColumnLayout {
spacing: 3
Text { text: "Display"; color: "#F3EFFF"; font.pixelSize: 28; font.bold: true }
Text { text: "Graphics adapter, screen scaling & night light"; color: "#A9A2C2"; font.pixelSize: 13 }
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 130
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#5C836CB8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 18
spacing: 6
Text {
text: systemMonitor.gpuName
color: "#F3EFFF"
font.pixelSize: 18
font.bold: true
}
Text {
text: "Graphics Driver: " + systemMonitor.gpuDriver
color: "#CDBDFF"
font.pixelSize: 13
}
Text {
text: systemMonitor.gpuUtilizationAvailable
? systemMonitor.gpuUtilizationText
: "GPU telemetry active via Linux DRM"
color: "#93E7C4"
font.pixelSize: 12
}
}
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 74
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#5C836CB8"
RowLayout {
anchors.fill: parent
anchors.margins: 16
ColumnLayout {
Layout.fillWidth: true
spacing: 2
Text { text: "Night Light"; color: "#F3EFFF"; font.pixelSize: 14; font.bold: true }
Text { text: "Warmer display colors after sunset"; color: "#A9A2C2"; font.pixelSize: 12 }
}
Switch { checked: false }
}
}
Item { Layout.fillHeight: true }
}
// =========================================================
// 7. POWER & BATTERY
// =========================================================
ColumnLayout {
spacing: 16
ColumnLayout {
spacing: 3
Text { text: "Power & Battery"; color: "#F3EFFF"; font.pixelSize: 28; font.bold: true }
Text { text: "Choose a performance profile for your session"; color: "#A9A2C2"; font.pixelSize: 13 }
}
RowLayout {
Layout.fillWidth: true
spacing: 12
Repeater {
model: [
{ mode: "Power Saver",  desc: "Extends battery life and reduces fan noise" },
{ mode: "Balanced",     desc: "Automatic balance of performance and efficiency" },
{ mode: "Performance",  desc: "Maximum responsiveness for gaming & builds" }
]
delegate: Rectangle {
required property var modelData
readonly property bool active: settingsWindow.selectedPowerMode === modelData.mode
Layout.fillWidth: true
Layout.preferredHeight: 110
radius: 16
color: active ? "#4D34665A" : "#52281F45"
border.width: active ? 2 : 1
border.color: active ? "#93E7C4" : "#5C836CB8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 14
spacing: 6
Text {
text: modelData.mode
color: active ? "#93E7C4" : "#F3EFFF"
font.pixelSize: 15
font.bold: true
}
Text {
text: modelData.desc
color: "#B9B2D1"
font.pixelSize: 12
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: settingsWindow.selectedPowerMode = modelData.mode
}
}
}
}
Item { Layout.fillHeight: true }
}
// =========================================================
// 8. PRIVACY & SECURITY
// =========================================================
ColumnLayout {
spacing: 16
ColumnLayout {
spacing: 3
Text { text: "Privacy & Security"; color: "#F3EFFF"; font.pixelSize: 28; font.bold: true }
Text { text: "On-demand ClamAV malware scanning and system security"; color: "#A9A2C2"; font.pixelSize: 13 }
}
Text { text: "Secure Boot & MOK Key Enrollment"; color: "#93E7C4"; font.pixelSize: 15; font.bold: true }
Rectangle {
    Layout.fillWidth: true
    Layout.preferredHeight: 136
    radius: 16
    color: "#52281F45"
    border.width: 1
    border.color: "#7593E7C4"
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Text { text: "MOK Code: " + systemInstallerBackend.mokCode; color: "#93E7C4"; font.family: "Monospace"; font.pixelSize: 14; font.bold: true; Layout.fillWidth: true }
            Button { text: "New Code"; implicitHeight: 30; onClicked: systemInstallerBackend.regenerateMokCode() }
            Button { text: "Re-Enroll MOK"; implicitHeight: 30; onClicked: systemInstallerBackend.enrollMokNow() }
        }
        Text { text: systemInstallerBackend.mokStatus; color: "#F3EFFF"; font.pixelSize: 11; font.bold: true }
        Text { text: "Missed or mistyped your MOK code on the blue UEFI screen? Click Re-Enroll MOK to queue a fresh one-time code for your next reboot (no OS reinstall needed)."; color: "#A9A2C2"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
    }
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 155
radius: 16
color: "#52281F45"
border.width: 1
border.color: securityScanner.available ? "#7593E7C4" : "#5C836CB8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 18
spacing: 8
RowLayout {
Layout.fillWidth: true
Text {
text: securityScanner.available ? "ClamAV Scanner Ready" : "ClamAV Scanner Unavailable"
color: securityScanner.available ? "#93E7C4" : "#CDBDFF"
font.pixelSize: 17
font.bold: true
Layout.fillWidth: true
}
Button {
text: "Choose Folder to Scan"
enabled: securityScanner.available && !securityScanner.busy
onClicked: securityScanDialog.open()
}
}
Text {
text: securityScanner.status
color: "#A9A2C2"
font.pixelSize: 12
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
Text {
text: securityScanner.result
color: securityScanner.result.startsWith("Clean")
? "#93E7C4"
: securityScanner.result.startsWith("Suspicious")
? "#F0BFA2" : "#CDBDFF"
font.pixelSize: 13
font.bold: true
}
}
}
Text {
text: "On-demand scanning only. Does not claim background real-time antivirus protection."
color: "#8E87A8"
font.pixelSize: 11
}
Item { Layout.fillHeight: true }
}
// =========================================================
// 9. USERS & ACCOUNTS
// =========================================================
ColumnLayout {
spacing: 16
ColumnLayout {
spacing: 3
Text { text: "Users & Accounts"; color: "#F3EFFF"; font.pixelSize: 28; font.bold: true }
Text { text: "Local desktop user profile and session privileges"; color: "#A9A2C2"; font.pixelSize: 13 }
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 100
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#7593E7C4"
RowLayout {
anchors.fill: parent
anchors.margins: 18
spacing: 14
Rectangle {
width: 54
height: 54
radius: 27
color: "#4D34665A"
border.width: 1
border.color: "#93E7C4"
Text {
anchors.centerIn: parent
text: "✦"
color: "#93E7C4"
font.pixelSize: 24
}
}
ColumnLayout {
Layout.fillWidth: true
spacing: 3
Text { text: "Celestial Local User"; color: "#F3EFFF"; font.pixelSize: 16; font.bold: true }
Text { text: "Administrator · Celestial OS Session"; color: "#93E7C4"; font.pixelSize: 12 }
}
}
}
Item { Layout.fillHeight: true }
}
// =========================================================
// 10. APPLICATIONS
// =========================================================
ColumnLayout {
spacing: 16
ColumnLayout {
spacing: 3
Text { text: "Applications"; color: "#F3EFFF"; font.pixelSize: 28; font.bold: true }
Text { text: "Manage installed apps and default Celestial OS programs"; color: "#A9A2C2"; font.pixelSize: 13 }
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 84
radius: 16
color: "#52281F45"
border.width: 1
border.color: "#7593E7C4"
RowLayout {
anchors.fill: parent
anchors.margins: 16
spacing: 12
ColumnLayout {
Layout.fillWidth: true
spacing: 2
Text { text: "Celestial Store"; color: "#F3EFFF"; font.pixelSize: 15; font.bold: true }
Text { text: "Browse, install and update native applications"; color: "#A9A2C2"; font.pixelSize: 12 }
}
Button {
text: "Open Celestial Store"
onClicked: appLauncher.launchRayeStore()
}
}
}
Repeater {
model: [
{ role: "Default Web Browser", app: "Firefox" },
{ role: "Default Terminal",    app: "Konsole" },
{ role: "File Manager",        app: "Celestial Files" }
]
delegate: Rectangle {
required property var modelData
Layout.fillWidth: true
Layout.preferredHeight: 58
radius: 14
color: "#44251D3E"
border.width: 1
border.color: "#457B65B0"
RowLayout {
anchors.fill: parent
anchors.margins: 14
Text { text: modelData.role; color: "#F3EFFF"; font.pixelSize: 14; font.bold: true; Layout.fillWidth: true }
Text { text: modelData.app; color: "#93E7C4"; font.pixelSize: 13; font.bold: true }
}
}
}
Item { Layout.fillHeight: true }
}
// =========================================================
// 11. ABOUT CELESTIAL OS
// =========================================================
ColumnLayout {
spacing: 16
ColumnLayout {
spacing: 3
Text { text: "About Celestial OS"; color: "#F3EFFF"; font.pixelSize: 28; font.bold: true }
Text { text: "Operating system details and hardware specifications"; color: "#A9A2C2"; font.pixelSize: 13 }
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 310
radius: 18
color: "#52281F45"
border.width: 1
border.color: "#7593E7C4"
ColumnLayout {
anchors.fill: parent
anchors.margins: 22
spacing: 10
Image {
Layout.alignment: Qt.AlignHCenter
Layout.preferredWidth: 160
Layout.preferredHeight: 100
source: "qrc:/qt/qml/Celestial/assets/celestial-galaxy-emblem.png"
fillMode: Image.PreserveAspectFit
sourceSize: Qt.size(320, 200)
}
Text {
Layout.alignment: Qt.AlignHCenter
text: "Celestial OS 1.0"
color: "#F3EFFF"
font.pixelSize: 22
font.bold: true
}
Text {
Layout.alignment: Qt.AlignHCenter
text: "Cosmic Liquid Glass Desktop · Built on Raye Linux"
color: "#93E7C4"
font.pixelSize: 13
font.bold: true
}
Rectangle { Layout.fillWidth: true; height: 1; color: "#389D84D8" }
Text {
text: "Processor: " + systemMonitor.cpuModel + " (" + String(systemMonitor.cpuLogicalCores) + " logical cores)"
color: "#E8E6F5"
font.pixelSize: 13
}
Text {
text: "Graphics: " + systemMonitor.gpuName
color: "#E8E6F5"
font.pixelSize: 13
}
Text {
text: "Framework: Qt 6 Native Shell"
color: "#A9A2C2"
font.pixelSize: 12
}
}
}
Item { Layout.fillHeight: true }
}
}
}
}
FolderDialog {
id: securityScanDialog
title: "Choose a folder to scan"
onAccepted: securityScanner.scanPath(securityScanDialog.selectedFolder.toLocalFile())
}
Dialog {
id: wifiPasswordDialog
title: "Connect to " + settingsWindow.selectedWifiSSID
modal: true
anchors.centerIn: parent
standardButtons: Dialog.Ok | Dialog.Cancel
ColumnLayout {
spacing: 12
width: 320
Text {
text: "Enter the Wi-Fi password. Leave empty for an open network."
color: "#E8E6F5"
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
TextField {
id: wifiPasswordField
Layout.fillWidth: true
placeholderText: "Wi-Fi password"
echoMode: TextInput.Password
}
}
onOpened: wifiPasswordField.text = ""
onAccepted: {
wifiManager.connectToNetwork(settingsWindow.selectedWifiSSID, wifiPasswordField.text)
wifiPasswordField.text = ""
}
}
}
