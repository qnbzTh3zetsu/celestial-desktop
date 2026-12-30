import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: panel

    property bool open: false
    property string desktopMode: "macos"
    property var selectedNetwork: ({})
    property bool passwordDialogOpen: false
    property bool passwordVisible: false

    readonly property bool isWin11: desktopMode === "win11"
    readonly property int flyoutRadius: isWin11 ? 8 : 24
    readonly property int cardRadius: isWin11 ? 6 : 16
    readonly property color accentColor: isWin11 ? "#60CDFF" : "#93E7C4"
    readonly property color textPrimary: isWin11 ? "#FFFFFF" : "#F3EFFF"
    readonly property color textSecondary: isWin11 ? "#B8B8B8" : "#B0A9C9"
    readonly property color surfaceCard: isWin11 ? "#353535" : "#442B204A"
    readonly property color surfaceCardHover: isWin11 ? "#404040" : "#5C392B63"
    readonly property color surfaceCardActive: isWin11 ? "#1E60CDFF" : "#4E326358"
    readonly property color borderDefault: isWin11 ? "#474747" : "#5C836CB8"

    signal closed()

    onOpenChanged: {
        if (!open) {
            passwordField.text = ""
            passwordVisible = false
            passwordDialogOpen = false
        }
    }

    Connections {
        target: wifiManager
        function onUpdated() {
            if (panel.passwordDialogOpen
                    && !wifiManager.connecting
                    && wifiManager.connectedNetwork.length > 0
                    && wifiManager.connectedNetwork === (panel.selectedNetwork.name || "")) {
                passwordField.text = ""
                passwordVisible = false
                panel.passwordDialogOpen = false
            }
        }
    }

    visible: open
    width: Math.min(404, Math.max(376, parent.width - 24))
    height: Math.min(540, Math.max(440, parent.height - 90))
    radius: flyoutRadius

    gradient: Gradient {
        GradientStop { position: 0.0; color: panel.isWin11 ? "#F42E2E2E" : "#E6281F45" }
        GradientStop { position: 1.0; color: panel.isWin11 ? "#F6242424" : "#DC120E24" }
    }

    border.width: 1
    border.color: isWin11 ? "#424242" : "#94A78BFA"
    z: 110

    opacity: open ? 1 : 0
    scale: open ? 1 : 0.96

    Behavior on opacity { NumberAnimation { duration: 180 } }
    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                width: 36; height: 36
                radius: panel.isWin11 ? 6 : 12
                color: panel.isWin11 ? "#383838" : "#4A3A2B62"
                border.width: 1
                border.color: wifiManager.wifiEnabled ? panel.accentColor : panel.borderDefault
                Image {
                    anchors.centerIn: parent
                    source: "qrc:/qt/qml/Celestial/qml/icons/celestial-wifi.svg"
                    width: 20; height: 20
                    fillMode: Image.PreserveAspectFit
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text { text: "Wi-Fi"; color: panel.textPrimary; font.pixelSize: 17; font.bold: true }
                Text {
                    text: wifiManager.wifiEnabled ? (wifiManager.wifiSearching ? "Scanning nearby networks…" : "Wireless networking") : "Turned off"
                    color: panel.textSecondary; font.pixelSize: 11
                }
            }

            Switch {
                id: wifiToggle
                checked: wifiManager.wifiEnabled
                enabled: !wifiManager.wifiBusy
                onToggled: wifiManager.setWifiEnabled(checked)
                implicitWidth: 44; implicitHeight: 24
                indicator: Rectangle {
                    implicitWidth: 44; implicitHeight: 24
                    x: wifiToggle.leftPadding; y: parent.height / 2 - height / 2
                    radius: 12
                    color: wifiToggle.checked ? (panel.isWin11 ? "#60CDFF" : "#2D6B5A") : (panel.isWin11 ? "#202020" : "#2E2447")
                    border.width: 1
                    border.color: wifiToggle.checked ? panel.accentColor : (panel.isWin11 ? "#8A8A8A" : "#6A5A96")
                    opacity: wifiToggle.enabled ? 1.0 : 0.45
                    Rectangle {
                        x: wifiToggle.checked ? parent.width - width - 4 : 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16; height: 16; radius: 8
                        color: wifiToggle.checked ? (panel.isWin11 ? "#141414" : "#EFFFF7") : (panel.isWin11 ? "#D0D0D0" : "#C5BCE0")
                    }
                }
            }

            Button {
                id: wifiCloseBtn
                text: "×"
                Layout.preferredWidth: 30; Layout.preferredHeight: 30
                onClicked: panel.closed()
                background: Rectangle {
                    radius: panel.isWin11 ? 6 : 15
                    color: wifiCloseBtn.hovered ? (panel.isWin11 ? "#424242" : "#543D7A") : (panel.isWin11 ? "#333333" : "#352652")
                    border.width: 1; border.color: panel.borderDefault
                }
                contentItem: Text { text: "×"; color: panel.textPrimary; font.pixelSize: 15; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
        }

        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 68
            radius: panel.cardRadius
            color: wifiManager.connectedNetwork.length > 0 ? panel.surfaceCardActive : panel.surfaceCard
            border.width: 1
            border.color: wifiManager.connectedNetwork.length > 0 ? panel.accentColor : panel.borderDefault

            RowLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 10
                Rectangle {
                    width: 10; height: 10; radius: 5
                    color: wifiManager.wifiBusy ? "#F2C97D" : wifiManager.connectedNetwork.length > 0 ? panel.accentColor : (panel.isWin11 ? "#757575" : "#6F678A")
                }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 2
                    Text {
                        Layout.fillWidth: true
                        text: wifiManager.wifiBusy ? (wifiManager.disconnecting ? "Disconnecting…" : wifiManager.connecting ? "Connecting…" : "Applying Wi-Fi state…") : wifiManager.connectedNetwork.length > 0 ? wifiManager.connectedNetwork : "Not connected"
                        color: panel.textPrimary; font.pixelSize: 14; font.bold: true; elide: Text.ElideRight
                    }
                    Text {
                        text: wifiManager.wifiBusy ? "Please wait" : wifiManager.connectedNetwork.length > 0 ? "Connected · Secured" : wifiManager.wifiEnabled ? "Select a network below to connect" : "Enable Wi-Fi to browse networks"
                        color: wifiManager.connectedNetwork.length > 0 || wifiManager.wifiEnabled ? panel.accentColor : panel.textSecondary
                        font.pixelSize: 11
                    }
                }
                Button {
                    id: disconnectBtn
                    visible: wifiManager.connectedNetwork.length > 0
                    text: wifiManager.disconnecting ? "Disconnecting…" : "Disconnect"
                    enabled: !wifiManager.wifiBusy
                    implicitHeight: 30; leftPadding: 12; rightPadding: 12
                    onClicked: wifiManager.disconnectFromNetwork()
                    background: Rectangle { radius: panel.isWin11 ? 6 : 10; color: disconnectBtn.hovered ? (panel.isWin11 ? "#484848" : "#563D7D") : (panel.isWin11 ? "#383838" : "#3E2C5E"); border.width: 1; border.color: panel.borderDefault }
                    contentItem: Text { text: disconnectBtn.text; color: panel.textPrimary; font.pixelSize: 11; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }
            }
        }

        Rectangle {
            visible: wifiManager.lastError.length > 0
            Layout.fillWidth: true; Layout.preferredHeight: 40
            radius: panel.isWin11 ? 6 : 12
            color: panel.isWin11 ? "#44272B" : "#55344F"
            border.width: 1; border.color: panel.isWin11 ? "#FF99A4" : "#A26685"
            Text { anchors.fill: parent; anchors.margins: 10; text: wifiManager.lastError; color: panel.isWin11 ? "#FFCCD2" : "#F3DDED"; font.pixelSize: 11; elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter }
        }

        RowLayout {
            Layout.fillWidth: true
            Text { text: "AVAILABLE NETWORKS"; color: panel.textSecondary; font.pixelSize: 10; font.bold: true; font.letterSpacing: 0.8 }
            Item { Layout.fillWidth: true }
            Button {
                id: refreshWifiBtn
                text: wifiManager.wifiSearching ? "Searching…" : "Refresh"
                enabled: wifiManager.wifiEnabled && !wifiManager.wifiBusy
                implicitHeight: 28; leftPadding: 12; rightPadding: 12
                onClicked: wifiManager.startDiscovery()
                background: Rectangle {
                    radius: panel.isWin11 ? 6 : 10
                    color: refreshWifiBtn.enabled ? (refreshWifiBtn.hovered ? (panel.isWin11 ? "#424242" : "#533C7A") : (panel.isWin11 ? "#353535" : "#3A2A58")) : (panel.isWin11 ? "#2A2A2A" : "#251C3A")
                    border.width: 1; border.color: refreshWifiBtn.enabled ? panel.borderDefault : "transparent"
                }

contentItem: Text { text: refreshWifiBtn.text; color: refreshWifiBtn.enabled ? panel.accentColor : panel.textSecondary; font.pixelSize: 11; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
}
ListView {
Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 8
model: wifiManager.availableNetworks
delegate: Rectangle {
id: networkRow
required property var modelData
width: ListView.view.width; height: 60
radius: panel.cardRadius
color: modelData.connected ? panel.surfaceCardActive : (networkRowMouse.containsMouse ? panel.surfaceCardHover : panel.surfaceCard)
border.width: 1
border.color: modelData.connected ? panel.accentColor : (networkRowMouse.containsMouse ? panel.accentColor : panel.borderDefault)
RowLayout {
anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 12
Item {
Layout.preferredWidth: 22; Layout.preferredHeight: 20
Row {
anchors.bottom: parent.bottom; spacing: 2
Repeater {
model: 4
delegate: Rectangle {
required property int index
anchors.bottom: parent.bottom; width: 3; height: 5 + index * 4; radius: 1.5
color: index * 25 < networkRow.modelData.strength ? (networkRow.modelData.connected ? panel.accentColor : (panel.isWin11 ? "#EAEAEA" : "#CDBDFF")) : (panel.isWin11 ? "#525252" : "#5B4E75")
}
}
}
}
ColumnLayout {
Layout.fillWidth: true; spacing: 3
Text { Layout.fillWidth: true; text: networkRow.modelData.name; color: panel.textPrimary; font.pixelSize: 13; font.bold: true; elide: Text.ElideRight }
Text { text: networkRow.modelData.security + " · " + networkRow.modelData.strength + "% signal"; color: panel.textSecondary; font.pixelSize: 11 }
}
Text { text: "›"; color: networkRow.modelData.connected ? panel.accentColor : panel.textSecondary; font.pixelSize: 18 }
}
MouseArea {
id: networkRowMouse
anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: {
selectedNetwork = networkRow.modelData
if (networkRow.modelData.requiresPassword) passwordDialogOpen = true
else wifiManager.connectToNetwork(networkRow.modelData.name, "")
}
}
}
Text {
anchors.centerIn: parent
visible: wifiManager.availableNetworks.length === 0
text: wifiManager.wifiEnabled ? "No networks found" : "Wi-Fi is disabled"
color: panel.textSecondary; font.pixelSize: 12
}
}
}
Rectangle {
visible: passwordDialogOpen
anchors.fill: parent
radius: panel.flyoutRadius
color: panel.isWin11 ? "#FA242424" : "#F2130E24"
border.width: 1
border.color: panel.isWin11 ? "#484848" : "#94A78BFA"
z: 200
ColumnLayout {
anchors.fill: parent; anchors.margins: 22; spacing: 14
ColumnLayout {
Layout.fillWidth: true; spacing: 4
Text { text: "Connect to " + (selectedNetwork.name || ""); color: panel.textPrimary; font.pixelSize: 18; font.bold: true; elide: Text.ElideRight; Layout.fillWidth: true }
Text { text: "Enter the network security key"; color: panel.textSecondary; font.pixelSize: 12 }
}
Rectangle {
Layout.fillWidth: true; Layout.preferredHeight: 44
radius: panel.isWin11 ? 6 : 12
color: panel.isWin11 ? "#1A1A1A" : "#251C35"
border.width: 1; border.color: passwordField.activeFocus ? panel.accentColor : panel.borderDefault
TextField {
id: passwordField
anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 44
placeholderText: "Password"
echoMode: passwordVisible ? TextInput.Normal : TextInput.Password
color: panel.textPrimary; placeholderTextColor: panel.isWin11 ? "#808080" : "#81798F"
background: Item {}
Keys.onReturnPressed: { if (text.length > 0 && !wifiManager.wifiBusy) wifiManager.connectToNetwork(selectedNetwork.name, text) }
}
Button {
id: eyeToggleBtn
anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
width: 32; height: 32; text: passwordVisible ? "◉" : "●"
onClicked: passwordVisible = !passwordVisible
background: Rectangle { radius: panel.isWin11 ? 4 : 8; color: eyeToggleBtn.hovered ? (panel.isWin11 ? "#363636" : "#443266") : "transparent" }
contentItem: Text { text: eyeToggleBtn.text; color: panel.accentColor; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
}
Text { visible: wifiManager.lastError.length > 0; text: wifiManager.lastError; color: panel.isWin11 ? "#FF99A4" : "#D98BA7"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
Item { Layout.fillHeight: true }
RowLayout {
Layout.fillWidth: true; spacing: 10
Item { Layout.fillWidth: true }
Button {
id: pwdCancelBtn; text: "Cancel"; implicitHeight: 34; leftPadding: 16; rightPadding: 16
onClicked: { passwordField.text = ""; passwordVisible = false; passwordDialogOpen = false }
background: Rectangle { radius: panel.isWin11 ? 6 : 10; color: pwdCancelBtn.hovered ? (panel.isWin11 ? "#404040" : "#473566") : (panel.isWin11 ? "#333333" : "#32244D"); border.width: 1; border.color: panel.borderDefault }
contentItem: Text { text: pwdCancelBtn.text; color: panel.textPrimary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
Button {
id: pwdConnectBtn; text: wifiManager.connecting ? "Connecting…" : "Connect"
enabled: !wifiManager.wifiBusy && passwordField.text.length > 0
implicitHeight: 34; leftPadding: 18; rightPadding: 18
onClicked: wifiManager.connectToNetwork(selectedNetwork.name, passwordField.text)
background: Rectangle { radius: panel.isWin11 ? 6 : 10; color: pwdConnectBtn.enabled ? (panel.isWin11 ? "#60CDFF" : "#5A3F83") : (panel.isWin11 ? "#2E2E2E" : "#271F3A"); border.width: 1; border.color: pwdConnectBtn.enabled ? panel.accentColor : "transparent" }
contentItem: Text { text: pwdConnectBtn.text; color: pwdConnectBtn.enabled ? (panel.isWin11 ? "#111111" : "#F3EFFF") : panel.textSecondary; font.pixelSize: 12; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
}
}
}
}
