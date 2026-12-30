
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window

    property string selectedApp: "None"
    property string desktopMode: systemSettingsBackend.desktopMode
    readonly property bool isWin11: desktopMode === "win11"
    onDesktopModeChanged: { if (systemSettingsBackend.desktopMode !== desktopMode) systemSettingsBackend.desktopMode = desktopMode }
    Connections { target: systemSettingsBackend; function onDesktopModeChanged() { window.desktopMode = systemSettingsBackend.desktopMode } }
    property string selectedWifiSSID: ""
    property bool wifiMenuOpen: false
    property bool bluetoothMenuOpen: false
    property bool calendarOpen: false
    property bool notificationOpen: false
    property bool allAppsOpen: false
    property string allAppsSearch: ""
    property string allAppsCategory: "All"

    function allAppsModel() {
        var apps = [
            { name: "Install Celestial OS", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-settings.svg", subtitle: "Install Celestial OS 1.0 to Disk", category: "System" },
            { name: "Files", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-files.svg", subtitle: "File Manager", category: "System" },
            { name: "Firefox", icon: "firefox", subtitle: "Firefox Browser", category: "Internet" },
            { name: "Terminal", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-terminal.svg", subtitle: "Konsole", category: "System" },
            { name: "Settings", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-settings.svg", subtitle: "Settings", category: "System" },
            { name: "Activity Monitor", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-monitor.svg", subtitle: "Task Manager", category: "System" },
            { name: "Celestial Store", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-store.svg", subtitle: "Official system store", category: "System" }
        ]
        var query = allAppsSearch.trim().toLowerCase()
        var filtered = []

        for (var i = 0; i < apps.length; i++) {
            var matchesCategory =
                allAppsCategory === "All"
                || apps[i].category === allAppsCategory
            var matchesSearch =
                query.length === 0
                || apps[i].name.toLowerCase().includes(query)
                || apps[i].subtitle.toLowerCase().includes(query)

            if (matchesCategory && matchesSearch)
                filtered.push(apps[i])
        }

        return filtered
    }

    function launchFromMenu(appName) {
        if (appName === "Celestial Store") {
            if (appLauncher.launchRayeStore())
                window.selectedApp = "Celestial Store"
            else
                window.selectedApp = "Celestial Store failed to launch"
            return
        }
        if (appName === "Files") {
            filesWindow.show()
            filesWindow.raise()
            filesWindow.requestActivate()
            return
        }
        if (appName === "Browser") {
            browserWindow.show()
            browserWindow.raise()
            browserWindow.requestActivate()
            return
        }
        const launched = appLauncher.launch(appName)
        window.selectedApp = launched ? appName : appName + " failed to launch"
    }
    property var currentTime: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: window.currentTime = new Date()
    }

    Shortcut {
        sequence: "Meta+L"
        context: Qt.WindowShortcut
        onActivated: appLauncher.lockScreen()
    }

    visible: true
    visibility: Window.Maximized
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnBottomHint
    width: Screen.width
    height: Screen.height
    minimumWidth: 900
    minimumHeight: 600

    title: "Celestial Desktop"
    Component.onCompleted: window.showMaximized()
    color: "#090710"

    Keys.onEscapePressed: {
        wifiMenuOpen = false
        bluetoothMenuOpen = false
        calendarOpen = false
        notificationOpen = false
        allAppsOpen = false
    }

    Image {
        anchors.fill: parent
        source: settingsWindow.selectedThemeMode === "Nebula Dusk"
                ? "qrc:/qt/qml/Celestial/qml/wallpapers/celestial-nebula-dusk.svg"
                : settingsWindow.selectedThemeMode === "Void Obsidian"
                  ? "qrc:/qt/qml/Celestial/qml/wallpapers/celestial-void-obsidian.svg"
                  : "qrc:/qt/qml/Celestial/qml/wallpapers/celestial-cosmic-glass.svg"
        fillMode: Image.PreserveAspectCrop
    }

Rectangle {
    anchors.fill: parent
    color: "#090710"
    opacity: 0.18
}

    Rectangle {
        id: topPanel
        visible: window.desktopMode === "macos"
        width: parent.width - 16
        height: 56
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 8
        radius: 16
        color: "#D0181A2C"
        border.width: 1
        border.color: "#66BDAAFF"

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            spacing: 12

            Button {
                id: applicationsButton
                text: "Applications"
                Layout.preferredWidth: 112
                Layout.preferredHeight: 30

                onClicked: applicationsMenu.open()

                background: Rectangle {
                    radius: 9
                    color: applicationsButton.hovered ? "#554064A1" : "#224D3A70"
                    border.width: 1
                    border.color: applicationsButton.hovered ? "#70C8B5FF" : "#3D9A82C2"

                    Behavior on color { ColorAnimation { duration: 160 } }
                    Behavior on border.color { ColorAnimation { duration: 160 } }
                }

                contentItem: Text {
                    text: applicationsButton.text
                    color: "#DDD8F0"
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                }

                Menu {
                    id: applicationsMenu
                    y: applicationsButton.height + 7
                    width: 190

                    background: Rectangle {
                        implicitWidth: 190
                        color: "#DD201A33"
                        border.color: "#80664A95"
                        radius: 12
                    }

                    MenuItem {
                        text: "File Manager"
                        onTriggered: window.launchFromMenu("Files")
                    }
                    MenuItem {
                        text: "Firefox"
                        onTriggered: window.launchFromMenu("Firefox")
                    }
                    MenuItem {
                        text: "Terminal (Konsole)"
                        onTriggered: window.launchFromMenu("Terminal")
                    }
                    MenuItem {
                        text: "System Settings"
                        onTriggered: window.launchFromMenu("Settings")
                    }
                    MenuItem {
                        text: "Activity Monitor"
                        onTriggered: {
                            activityMonitorWindow.show()
                            activityMonitorWindow.raise()
                            activityMonitorWindow.requestActivate()
                        }
                    }
                    MenuItem {
                        text: "Celestial Store"
                        onTriggered: {
                            appLauncher.launchRayeStore()
                        }
                    }
                    MenuSeparator {}
                    MenuItem {
                        text: "Install Celestial OS 1.0"
                        onTriggered: {
                            celestialInstallerWindow.resetInstaller()
                            celestialInstallerWindow.show()
                            celestialInstallerWindow.raise()
                            celestialInstallerWindow.requestActivate()
                        }
                    }
                    MenuItem {
                        text: "Switch to Windows 11 Mode"
                        onTriggered: {
                            appLauncher.launchCommand("/usr/local/bin/celestial-switch-mode win11")
                        }
                    }
                    MenuSeparator {}
                    MenuItem {
                        text: "Install Celestial OS 1.0"
                        onTriggered: {
                            celestialInstallerWindow.resetInstaller()
                            celestialInstallerWindow.show()
                            celestialInstallerWindow.raise()
                            celestialInstallerWindow.requestActivate()
                        }
                    }
                    MenuItem {
                        text: "Switch to Windows 11 Mode"
                        onTriggered: {
                            appLauncher.launchCommand("/usr/local/bin/celestial-switch-mode win11")
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Button {
                id: layoutSwitchTopBtn
                text: "Win 11 UI"
                Layout.preferredWidth: 84
                Layout.preferredHeight: 30
                onClicked: {
                    window.desktopMode = "win11"
                    settingsWindow.selectedDesktopLayout = "win11"
                }
                background: Rectangle {
                    radius: 9
                    color: layoutSwitchTopBtn.hovered ? "#554064A1" : "#283A2C58"
                    border.width: 1
                    border.color: layoutSwitchTopBtn.hovered ? "#93E7C4" : "#449A82C2"
                }
                contentItem: Text {
                    text: layoutSwitchTopBtn.text
                    color: "#93E7C4"
                    font.pixelSize: 12
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            Button {
                id: wifiButton
                text: wifiManager.wifiEnabled ? window.t("wifi") : window.t("wifiOff")
                Layout.preferredHeight: 30
                onClicked: {
                    bluetoothMenuOpen = false
                    calendarOpen = false
                    notificationOpen = false
                    wifiMenuOpen = !wifiMenuOpen
                }

                background: Rectangle {
                    radius: 9
                    color: wifiButton.hovered ? "#554064A1" : "transparent"
                    border.width: 1
                    border.color: wifiButton.hovered ? "#70C8B5FF" : "#3D9A82C2"
                    Behavior on color { ColorAnimation { duration: 160 } }
                }
                leftPadding: 8
                rightPadding: 10
                contentItem: RowLayout {
                    spacing: 5
                    Image {
                        source: "qrc:/qt/qml/Celestial/qml/icons/celestial-wifi.svg"
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        text: wifiButton.text
                        color: wifiManager.wifiEnabled ? "#BFEFD8" : "#C8C5D8"
                        font.pixelSize: 12
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Button {
                id: bluetoothButton
                text: !bluetoothManager.adapterAvailable
                      ? "Unavailable"
                      : bluetoothManager.discovering
                        ? "Scanning"
                        : bluetoothManager.bluetoothEnabled
                        ? "Bluetooth" : "Off"
                Layout.preferredHeight: 30
                onClicked: {
                    wifiMenuOpen = false
                    calendarOpen = false
                    notificationOpen = false
                    bluetoothMenuOpen = !bluetoothMenuOpen
                }

                background: Rectangle {
                    radius: 9
                    color: bluetoothButton.hovered ? "#554064A1" : "transparent"
                    border.width: 1
                    border.color: bluetoothButton.hovered ? "#70C8B5FF" : "#3D9A82C2"
                    Behavior on color { ColorAnimation { duration: 160 } }
                }
                leftPadding: 8
                rightPadding: 10
                contentItem: RowLayout {
                    spacing: 5
                    Image {
                        source: "qrc:/qt/qml/Celestial/qml/icons/celestial-bluetooth.svg"
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        text: bluetoothButton.text
                        color: bluetoothManager.bluetoothEnabled ? "#C7B4FF" : "#C8C5D8"
                        font.pixelSize: 12
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Rectangle {
                width: 1
                height: 18
                color: "#4C8E7DA8"
            }

            Button {
                id: notificationButton
                Layout.preferredWidth: 34
                Layout.preferredHeight: 30
                onClicked: {
                    wifiMenuOpen = false
                    bluetoothMenuOpen = false
                    calendarOpen = false
                    notificationOpen = !notificationOpen
                }
                background: Rectangle {
                    radius: 9
                    color: notificationButton.hovered
                           ? "#554064A1" : "transparent"
                    border.width: 1
                    border.color: "#3D9A82C2"
                }
                contentItem: Image {
                    anchors.fill: parent
                    anchors.margins: 7
                    source: "qrc:/qt/qml/Celestial/qml/icons/celestial-notifications.svg"
                    fillMode: Image.PreserveAspectFit
                    sourceSize: Qt.size(20, 20)
                    opacity: notificationManager.unreadCount > 0
                             ? 1 : 0.72
                }
            }

            Button {
                id: clockButton
                text: Qt.formatDateTime(window.currentTime, "ddd, h:mm ap")
                Layout.preferredWidth: 124
                Layout.preferredHeight: 40
                onClicked: {
                    wifiMenuOpen = false
                    bluetoothMenuOpen = false
                    notificationOpen = false
                    calendarOpen = !calendarOpen
                }
                background: Rectangle {
                    radius: 12
                    color: clockButton.hovered
                           ? "#554064A1" : "#1C30263D"
                    border.width: 1
                    border.color: clockButton.hovered
                                  ? "#85CDB8F0" : "#3D9A82C2"
                }
                contentItem: RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 7
                    Image {
                        source: "qrc:/qt/qml/Celestial/qml/icons/celestial-calendar.svg"
                        Layout.preferredWidth: 18
                        Layout.preferredHeight: 18
                        fillMode: Image.PreserveAspectFit
                    }
                    ColumnLayout {
                        spacing: 0
                        Text {
                            text: Qt.formatDateTime(window.currentTime, "ddd, MMM d")
                            color: "#AAA5BD"
                            font.pixelSize: 9
                        }
                        Text {
                            text: Qt.formatDateTime(window.currentTime, "h:mm ap")
                            color: "#F1ECFF"
                            font.pixelSize: 13
                            font.bold: true
                        }
                    }
                }
            }
        }
    }


    Rectangle {
        id: dockGlow
        readonly property bool isWin11: window.desktopMode === "win11"
        width: isWin11 ? parent.width : Math.min(656, parent.width - 24)
        height: isWin11 ? 64 : (dock.height + 20)
        radius: isWin11 ? 0 : (dock.radius + 10)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: isWin11 ? 0 : 6
        color: isWin11 ? "transparent" : "#185A3A83"

        Rectangle {
            id: dock
            readonly property bool isWin11: window.desktopMode === "win11"
            readonly property int iconSize:
                isWin11 ? 42 : (dockGlow.width < 500 ? 52 : 60)
            readonly property int iconSpacing:
                isWin11 ? 8 : (dockGlow.width < 500 ? 6 : 12)

            width: isWin11 ? parent.width : Math.min(620, dockGlow.width - 36)
            height: isWin11 ? 64 : 92
            radius: isWin11 ? 0 : 24
            anchors.centerIn: parent
            color: isWin11 ? "#EE202020" : "#D52A1C3C"
            border.width: 1
            border.color: "#88C4A7E8"

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 20
                radius: 24
                color: "#18FFFFFF"
                clip: true
            }

            RowLayout {
                id: win11LeftBar
                visible: dock.isWin11
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Button {
                    text: "macOS Glass"
                    implicitHeight: 34
                    onClicked: {
                        window.desktopMode = "macos"
                        settingsWindow.selectedDesktopLayout = "macos"
                    }
                    background: Rectangle {
                        radius: 10
                        color: "#38291E4A"
                        border.width: 1
                        border.color: "#6693E7C4"
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "#93E7C4"
                        font.pixelSize: 11
                        font.bold: true
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        leftPadding: 10; rightPadding: 10
                    }
                }
            }

            RowLayout {
                id: win11SystemTray
                visible: dock.isWin11
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Button {
                    text: wifiManager.wifiEnabled ? "Wi-Fi" : "Wi-Fi Off"
                    implicitHeight: 34
                    onClicked: {
                        window.bluetoothMenuOpen = false
                        window.calendarOpen = false
                        window.notificationOpen = false
                        window.wifiMenuOpen = !window.wifiMenuOpen
                    }
                    background: Rectangle { radius: 9; color: window.wifiMenuOpen ? "#5C432F75" : "#2E231B42"; border.width: 1; border.color: "#558C73C8" }
                    contentItem: Text { text: parent.text; color: "#F3EFFF"; font.pixelSize: 11; leftPadding: 8; rightPadding: 8; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    text: "BT"
                    implicitHeight: 34
                    onClicked: {
                        window.wifiMenuOpen = false
                        window.calendarOpen = false
                        window.notificationOpen = false
                        window.bluetoothMenuOpen = !window.bluetoothMenuOpen
                    }
                    background: Rectangle { radius: 9; color: window.bluetoothMenuOpen ? "#5C432F75" : "#2E231B42"; border.width: 1; border.color: "#558C73C8" }
                    contentItem: Text { text: parent.text; color: "#F3EFFF"; font.pixelSize: 11; leftPadding: 8; rightPadding: 8; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    text: "Alerts"
                    implicitHeight: 34
                    onClicked: {
                        window.wifiMenuOpen = false
                        window.bluetoothMenuOpen = false
                        window.calendarOpen = false
                        window.notificationOpen = !window.notificationOpen
                    }
                    background: Rectangle { radius: 9; color: window.notificationOpen ? "#5C432F75" : "#2E231B42"; border.width: 1; border.color: "#558C73C8" }
                    contentItem: Text { text: parent.text; color: "#93E7C4"; font.pixelSize: 11; font.bold: true; leftPadding: 8; rightPadding: 8; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    text: Qt.formatDateTime(new Date(), "h:mm ap · MMM d")
                    implicitHeight: 34
                    onClicked: {
                        window.wifiMenuOpen = false
                        window.bluetoothMenuOpen = false
                        window.notificationOpen = false
                        window.calendarOpen = !window.calendarOpen
                    }
                    background: Rectangle { radius: 9; color: window.calendarOpen ? "#5C432F75" : "#2E231B42"; border.width: 1; border.color: "#558C73C8" }
                    contentItem: Text { text: parent.text; color: "#F3EFFF"; font.pixelSize: 11; font.bold: true; leftPadding: 10; rightPadding: 10; verticalAlignment: Text.AlignVCenter }
                }
            }

            RowLayout {
                anchors.centerIn: parent
                spacing: dock.iconSpacing

                Repeater {
                    model: [
                        { name: "Home", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-home.svg", accent: "#CDB8FF" },
                        { name: "Files", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-files.svg", accent: "#86DABB" },
                        { name: "Firefox", icon: "firefox", accent: "#BCA6FF" },
                        { name: "Settings", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-settings.svg", accent: "#A7D8C5" },
                        { name: "Terminal", icon: "qrc:/qt/qml/Celestial/qml/icons/celestial-terminal.svg", accent: "#D5C5FF" }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        width: dock.iconSize
                        height: dock.iconSize
                        radius: 15
                        scale: dockMouse.containsMouse ? 1.10 : 1.0
                        color: dockMouse.containsMouse
                               ? "#705A3E88"
                               : "#553A2C58"
                        border.width: 1
                        border.color: dockMouse.containsMouse
                                      ? modelData.accent
                                      : "#4BC4A7E8"

                        Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 170 } }
                        Behavior on border.color { ColorAnimation { duration: 170 } }

                        Image {
                            anchors.fill: parent
                            anchors.margins: 8
                            source: modelData.icon.startsWith("firefox")
                                    ? "image://icons/firefox"
                                    : modelData.icon
                            fillMode: Image.PreserveAspectFit
                            sourceSize: Qt.size(40, 40)
                        }

                        Rectangle {
                            width: 5
                            height: 5
                            radius: 3
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: -9
                            color: "#B5F0D4"
                            visible: dockMouse.containsMouse
                        }

                        MouseArea {
                            id: dockMouse
                            anchors.fill: parent
                            hoverEnabled: true

                            onClicked: {
                                if (modelData.name === "Settings") {
                                    settingsWindow.show()
                                    settingsWindow.raise()
                                    settingsWindow.requestActivate()
                                } else if (modelData.name === "Files"
                                           || modelData.name === "Terminal"
                                           || modelData.name === "Firefox") {
                                    window.launchFromMenu(modelData.name)
                                } else {
                                    window.selectedApp = modelData.name
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    width: 1
                    height: 44
                    color: "#668C78A8"
                }

                Rectangle {
                    id: allAppsButton
                    width: dock.iconSize
                    height: dock.iconSize
                    radius: 15
                    scale: allAppsMouse.containsMouse ? 1.10 : 1.0
                    color: allAppsOpen
                           ? "#786F5AAA"
                           : allAppsMouse.containsMouse ? "#705A3E88" : "#553A2C58"
                    border.width: 1
                    border.color: allAppsOpen || allAppsMouse.containsMouse
                                  ? "#C8B8FF"
                                  : "#4BC4A7E8"

                    Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: 170 } }
                    Behavior on border.color { ColorAnimation { duration: 170 } }

                    Grid {
                        columns: 3
                        spacing: 4
                        anchors.centerIn: parent

                        Repeater {
                            model: 9
                            delegate: Rectangle {
                                width: 5
                                height: 5
                                radius: 2
                                color: "#E0D4FF"
                            }
                        }
                    }

                    MouseArea {
                        id: allAppsMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: allAppsOpen = !allAppsOpen
                    }
                }
            }
        }
    }

    Rectangle {
        id: allAppsLauncher
        visible: allAppsOpen
        anchors.fill: parent
        anchors.margins: 12
        radius: 24
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#FA140F26" }
            GradientStop { position: 0.55; color: "#F80D0A1B" }
            GradientStop { position: 1.0; color: "#FA080612" }
        }
        border.width: 1
        border.color: "#669D84D8"
        z: 120
        opacity: allAppsOpen ? 1 : 0
        scale: allAppsOpen ? 1 : 0.96

        Behavior on opacity { NumberAnimation { duration: 180 } }
        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: "✦"
                    color: "#93E7C4"
                    font.pixelSize: 20
                    font.bold: true
                }

                Text {
                    text: window.t("allApps")
                    color: "#F3EFFF"
                    font.pixelSize: 22
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Button {
                    id: closeAllAppsButton
                    text: window.t("close")
                    implicitHeight: 34
                    leftPadding: 16
                    rightPadding: 16
                    onClicked: allAppsOpen = false
                    background: Rectangle {
                        radius: 10
                        color: closeAllAppsButton.hovered ? "#583E7A" : "#3E2B59"
                        border.width: 1
                        border.color: closeAllAppsButton.hovered ? "#93E7C4" : "#74624E96"
                    }
                    contentItem: Text {
                        text: closeAllAppsButton.text
                        color: "#F1ECFF"
                        font.pixelSize: 12
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: false
                Layout.preferredWidth: Math.min(allAppsLauncher.width - 48, 720)
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredHeight: 46
                radius: 14
                color: "#48261D42"
                border.width: 1
                border.color: allAppsSearchField.activeFocus ? "#93E7C4" : "#66836CB8"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: "⌕"
                        color: "#93E7C4"
                        font.pixelSize: 18
                    }

                    TextField {
                        id: allAppsSearchField
                        Layout.fillWidth: true
                        placeholderText: window.t("searchApps")
                        font.pixelSize: 14
                        text: allAppsSearch
                        onTextChanged: allAppsSearch = text
                        color: "#F3EFFF"
                        placeholderTextColor: "#8E87A8"
                        background: Item {}
                    }

                    Button {
                        visible: allAppsSearch.length > 0
                        text: "×"
                        implicitWidth: 24
                        implicitHeight: 24
                        background: Rectangle {
                            radius: 12
                            color: "#38FFFFFF"
                        }
                        contentItem: Text {
                            text: "×"
                            color: "#F3EFFF"
                            font.pixelSize: 13
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: {
                            allAppsSearchField.text = ""
                            allAppsSearch = ""
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: false
                Layout.alignment: Qt.AlignHCenter
                spacing: 10

                Repeater {
                    model: ["All", "System", "Internet"]

                    delegate: Button {
                        id: allAppsCategoryButton
                        required property string modelData
                        readonly property bool active: allAppsCategory === modelData
                        text: modelData
                        Layout.preferredHeight: 34
                        Layout.preferredWidth: 88
                        onClicked: allAppsCategory = modelData

                        background: Rectangle {
                            radius: 10
                            color: allAppsCategoryButton.active
                                   ? "#5E453276"
                                   : allAppsCategoryButton.hovered ? "#423159" : "#2D2345"
                            border.width: 1
                            border.color: allAppsCategoryButton.active
                                          ? "#93E7C4"
                                          : "#557B65B0"
                        }

                        contentItem: Text {
                            text: allAppsCategoryButton.text
                            color: allAppsCategoryButton.active ? "#F5F2FF" : "#CFC9E4"
                            font.pixelSize: 13
                            font.bold: allAppsCategoryButton.active
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            GridView {
                Layout.fillWidth: false
                Layout.fillHeight: true
                Layout.preferredWidth: Math.min(allAppsLauncher.width - 48, 960)
                Layout.alignment: Qt.AlignHCenter
                cellWidth: 160
                cellHeight: 156
                clip: true
                model: allAppsModel()

                delegate: Rectangle {
                    required property var modelData
                    width: 148
                    height: 144
                    radius: 18
                    color: appMouse.containsMouse ? "#6248347A" : "#44281F45"
                    border.width: 1
                    border.color: appMouse.containsMouse ? "#93E7C4" : "#557E67B5"

                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    Column {
                        anchors.centerIn: parent
                        width: parent.width - 16
                        spacing: 6

                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 60
                            height: 60
                            source: modelData.icon.startsWith("qrc:")
                                    ? modelData.icon
                                    : "image://icons/" + modelData.icon
                            fillMode: Image.PreserveAspectFit
                            sourceSize: Qt.size(96, 96)
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData.name
                            color: "#F3EFFF"
                            font.pixelSize: 14
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData.subtitle
                            color: appMouse.containsMouse ? "#93E7C4" : "#A9A2C2"
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: appMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            allAppsOpen = false
                            if (modelData.name === "Settings") {
                                settingsWindow.show()
                                settingsWindow.raise()
                                settingsWindow.requestActivate()
                            } else if (modelData.name === "Activity Monitor") {
                                activityMonitorWindow.show()
                                activityMonitorWindow.raise()
                                activityMonitorWindow.requestActivate()
                            } else {
                                window.launchFromMenu(modelData.name)
                            }

}
}
}
}
}
}
    SettingsWindow {
        id: settingsWindow
        visible: false
        langCode: window.langCode
        onLangCodeChanged: { window.langCode = langCode; systemSettingsBackend.langCode = langCode }
    }

    ActivityMonitor {
        id: activityMonitorWindow
        visible: false
        transientParent: window
    }

    SoftwareInstaller {
        id: softwareInstallerWindow
        visible: false
        transientParent: window
   }

    FilesWindow {
        id: filesWindow
        visible: false
        transientParent: window
    }

    Connections {
        target: fileManager

        function onDebianPackageSelected(path) {
            appStoreWindow.openDebPackage(path)
        }

        function onBrowserUrlSelected(url) {
            browserWindow.show()
            browserWindow.raise()
            browserWindow.requestActivate()
            browserWindow.navigateAddress(url)
        }
    }

    AppStoreWindow {
        id: appStoreWindow
        visible: false
        transientParent: window
    }

    BrowserWindow {
        id: browserWindow
        visible: false
        transientParent: window
    }

    SystemWiFiPopover {
        desktopMode: window.desktopMode
        open: window.wifiMenuOpen
        y: window.desktopMode === "win11" ? (parent.height - height - 74) : 72
        anchors.right: parent.right
        anchors.rightMargin: window.desktopMode === "win11" ? 18 : 150
        onClosed: window.wifiMenuOpen = false
    }

    SystemBluetoothPopover {
        desktopMode: window.desktopMode
        open: window.bluetoothMenuOpen
        y: window.desktopMode === "win11" ? (parent.height - height - 74) : 72
        anchors.right: parent.right

anchors.rightMargin: 18
onClosed: window.bluetoothMenuOpen = false
}
CalendarPopover {
        desktopMode: window.desktopMode
open: window.calendarOpen
y: window.desktopMode === "win11" ? (parent.height - height - 74) : 72
anchors.right: parent.right
anchors.rightMargin: 18
onClosed: window.calendarOpen = false
}

    Connections {
        target: notificationManager
        function onActionRequested(actionId) {
            if (actionId === "open_calendar") {
                window.notificationOpen = false
                window.calendarOpen = true
            } else if (actionId === "open_notifications") {
                window.notificationOpen = true
            }
        }
    }

    NotificationCenter {
        desktopMode: window.desktopMode
        open: window.notificationOpen
        anchors.top: parent.top
        anchors.topMargin: 64
        anchors.right: parent.right
        anchors.rightMargin: 18
        onClosed: window.notificationOpen = false
    }

    // TOP PANEL WI-FI MENU
    Rectangle {
        visible: false
        width: 300
        height: 340
        anchors.top: parent.top
        anchors.topMargin: 48
        anchors.right: parent.right
        anchors.rightMargin: 150
        radius: 18
        color: "#E51D1931"
        border.width: 1
        border.color: "#83BDAAFF"
        z: 100

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            Text {
                text: "Wi-Fi"
                color: "#F1ECFF"
                font.pixelSize: 17
                
                font.bold: true
            }

            Text {
                text: wifiManager.wifiEnabled
                      ? "Connected: " + (wifiManager.connectedNetwork || "Not connected")
                      : "Wi-Fi is disabled"
                color: "#BFEFD8"
                wrapMode: Text.Wrap
            }

            RowLayout {
                Button {
                    id: wifiRefreshButton
                    text: "Refresh"
                    onClicked: wifiManager.refresh()
                    background: Rectangle {
                        radius: 8
                        color: "#45322666"
                        border.color: "#76664A95"
                    }
                    contentItem: Text {
                        text: wifiRefreshButton.text
                        color: "#DDD8F0"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    id: wifiDisconnectButton
                    text: "Disconnect"
                    enabled: wifiManager.connectedNetwork !== ""
                    onClicked: wifiManager.disconnectFromNetwork()
                    background: Rectangle {
                        radius: 8
                        color: enabled ? "#45322666" : "#252027"
                        border.color: enabled ? "#76664A95" : "#403A45"
                    }
                    contentItem: Text {
                        text: wifiDisconnectButton.text
                        color: wifiDisconnectButton.enabled ? "#DDD8F0" : "#777187"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    id: wifiCloseButton
                    text: "Close"
                    onClicked: window.wifiMenuOpen = false
                    background: Rectangle {
                        radius: 8
                        color: "#45322666"
                        border.color: "#76664A95"
                    }
                    contentItem: Text {
                        text: wifiCloseButton.text
                        color: "#DDD8F0"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 5
                model: wifiManager.availableNetworks

                delegate: Button {
                    required property var modelData
                    width: ListView.view.width
                    text: modelData.name + " · " + modelData.strength + "%"
                    onClicked: {
                        window.selectedWifiSSID = modelData.name
                        window.wifiMenuOpen = false
                        settingsWindow.show()
                    }
                }
            }
        }
    }

    // TOP PANEL BLUETOOTH MENU
    Rectangle {
        visible: false
        width: 350
        height: 430
        anchors.top: parent.top
        anchors.topMargin: 48
        anchors.right: parent.right
        anchors.rightMargin: 18
        radius: 18
        color: "#EB1C1631"
        border.width: 1
        border.color: "#91BDAAFF"
        z: 100

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                Rectangle {
                    width: 38
                    height: 38
                    radius: 12
                    color: "#5A3D75A8"
                    border.width: 1
                    border.color: "#79C6B2FF"

                    Text {
                        anchors.centerIn: parent
                        text: "ᛒ"
                        color: "#D9C7FF"
                        font.pixelSize: 20
                        font.bold: true
                    }
                }

                ColumnLayout {
                    spacing: 2

                    Text {
                        text: "Bluetooth"
                        color: "#F1ECFF"
                        font.pixelSize: 17
                        font.bold: true
                    }

                    Text {
                        text: bluetoothManager.bluetoothEnabled
                              ? (bluetoothManager.discovering ? "Scanning for devices" : "Bluetooth is on")
                              : "Bluetooth is off"
                        color: bluetoothManager.bluetoothEnabled ? "#BFEFD8" : "#A9A5B9"
                        font.pixelSize: 11
                    }
                }

                Item { Layout.fillWidth: true }

                Switch {
                    checked: bluetoothManager.bluetoothEnabled
                    onToggled: bluetoothManager.setBluetoothEnabled(checked)
                }

                Button {
                    id: bluetoothMenuCloseButton
                    text: "×"
                    Layout.preferredWidth: 30
                    Layout.preferredHeight: 30
                    onClicked: window.bluetoothMenuOpen = false
                    background: Rectangle {
                        radius: 15
                        color: "#40312666"
                        border.width: 1
                        border.color: "#665D43A4"
                    }
                    contentItem: Text {
                        text: bluetoothMenuCloseButton.text
                        color: "#D9D2EF"
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 54
                radius: 14
                color: bluetoothManager.discovering ? "#593F6F96" : "#452F555E"
                border.width: 1
                border.color: bluetoothManager.discovering ? "#AEBDAAFF" : "#566EAA84"

                Behavior on color { ColorAnimation { duration: 180 } }
                Behavior on border.color { ColorAnimation { duration: 180 } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: bluetoothManager.discovering ? "#93E7C4" : "#9A92AD"

                        SequentialAnimation on scale {
                            running: bluetoothManager.discovering
                            loops: Animation.Infinite
                            NumberAnimation { from: 1.0; to: 1.8; duration: 700 }
                            NumberAnimation { from: 1.8; to: 1.0; duration: 700 }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: bluetoothManager.discovering
                              ? "Discovering nearby devices..."
                              : "Discovery is stopped"
                        color: "#DDD5EE"
                        font.pixelSize: 12
                    }

                    Button {
                        id: bluetoothScanButton
                        text: bluetoothManager.discovering ? "Stop" : "Scan"
                        Layout.preferredWidth: bluetoothManager.discovering ? 64 : 72
                        Layout.preferredHeight: 34
                        enabled: bluetoothManager.bluetoothEnabled

                        onClicked: {
                            if (bluetoothManager.discovering)
                                bluetoothManager.stopDiscovery()
                            else
                                bluetoothManager.startDiscovery()
                        }

                        background: Rectangle {
                            radius: 10
                            color: bluetoothScanButton.enabled
                                ? (bluetoothScanButton.down ? "#7456A5" : "#5A3F83")
                                : "#332F43"
                                   
                            
                            border.width: 1
                            border.color: bluetoothScanButton.enabled ? "#A5C6A9FF" : "#4C465F"
                        }

                        contentItem: Text {
                            text: bluetoothScanButton.text
                            color: bluetoothScanButton.enabled ? "#F4EFFD" : "#777187"
                            font.pixelSize: 12
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    Button {
                        id: bluetoothRefreshButton
                        text: "↻"
                        Layout.preferredWidth: 34
                        Layout.preferredHeight: 34
                        onClicked: bluetoothManager.refresh()
                        background: Rectangle {
                            radius: 10
                            color: bluetoothRefreshButton.down ? "#604681" : "#403057"
                            border.width: 1
                            border.color: "#74624E96"
                        }
                        contentItem: Text {
                            text: bluetoothRefreshButton.text
                            color: "#CDBDFF"
                            font.pixelSize: 16
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 8
                model: bluetoothManager.devices

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: 92
                    radius: 14
                    color: modelData.connected ? "#543D695E" : "#442F555E"
                    border.width: 1
                    border.color: modelData.connected ? "#8C9AE7C4" : "#5C60437C"

                    Behavior on color { ColorAnimation { duration: 180 } }
                    Behavior on border.color { ColorAnimation { duration: 180 } }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                Layout.preferredWidth: 30
                                Layout.preferredHeight:	 30
                                radius: 9
                                color: "#5A3D75A8"

                                Text {
                                    anchors.centerIn: parent
                                    text: "ᛒ"
                                    color: "#D9C7FF"
                                    font.pixelSize: 15
                                    font.bold: true
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: modelData.name || "Unknown device"
                                    color: "#F0EBFA"
                                    font.pixelSize: 13
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: modelData.connected ? "Connected"
                                          : modelData.paired ? "Paired · Disconnected"
                                          : "Available"
                                    color: modelData.connected ? "#BFEFD8"
                                          : modelData.paired ? "#CDBBFF"
                                          : "#AAA5BD"
                                    font.pixelSize: 10
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Button {
                                id: bluetoothPairButton
                                visible: !modelData.paired
                                text: "Pair"
                                onClicked: bluetoothManager.pairDevice(modelData.path)
                                background: Rectangle {
                                    radius: 8
                                    color: bluetoothPairButton.down ? "#7456A5" : "#503D72"
                                    border.width: 1
                                    border.color: "#9A71B3D7"
                                }
                                contentItem: Text {
                                    text: bluetoothPairButton.text
                                    color: "#F0EAFB"
                                    font.pixelSize: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            Button {
                                id: bluetoothConnectButton
                                visible: modelData.paired && !modelData.connected
                                text: "Connect"
                                onClicked: bluetoothManager.connectDevice(modelData.path)
                                background: Rectangle {
                                    radius: 8
                                    color: bluetoothConnectButton.down ? "#4F846F" : "#3D6759"
                                    border.width: 1
                                    border.color: "#799ECBAE"
                                }
                                contentItem: Text {
                                    text: bluetoothConnectButton.text
                                    color: "#DFF7EA"
                                    font.pixelSize: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            Button {
                                id: bluetoothDisconnectButton
                                visible: modelData.connected
                                text: "Disconnect"
                                onClicked: bluetoothManager.disconnectDevice(modelData.path)
                                background: Rectangle {
                                    radius: 8
                                    color: bluetoothDisconnectButton.down ? "#604681" : "#463059"
                                    border.width: 1
                                    border.color: "#8A7AB1"
                                }
                                contentItem: Text {
                                    text: bluetoothDisconnectButton.text
                                    color: "#E8DFFF"
                                    font.pixelSize: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: bluetoothManager.devices.length === 0
                    text: !bluetoothManager.bluetoothEnabled
                          ? "Bluetooth is disabled"
                          : bluetoothManager.discovering
                            ? "Looking for nearby devices..."
                            : "No devices found"
                    color: "#AAA5BD"
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }
    }
}
