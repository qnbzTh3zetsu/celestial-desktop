import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: panel

    property bool open: false
    property string desktopMode: "macos"
    readonly property bool isWin11: desktopMode === "win11"
    property bool nearbyBoxOpen: false
    property bool pairingConfirmationOpen: false
    property bool forgetConfirmationOpen: false
    property var selectedDevice: ({})

    function savedDevices() {
        var list = bluetoothManager.devices || []
        var saved = []
        for (var i = 0; i < list.length; i++) {
            if (list[i].paired)
                saved.push(list[i])
        }
        return saved
    }

    function nearbyDevices() {
        var list = bluetoothManager.devices || []
        var found = []
        for (var i = 0; i < list.length; i++) {
            if (!list[i].paired)
                found.push(list[i])
        }
        return found
    }

    onOpenChanged: {
        if (!open) {
            if (nearbyBoxOpen)
                bluetoothManager.stopDiscovery()
            nearbyBoxOpen = false
            pairingConfirmationOpen = false
            forgetConfirmationOpen = false
        }
    }

    visible: open
    width: 360
    height: 450
    radius: 26
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#D82A2048" }
        GradientStop { position: 1.0; color: "#B8121025" }
    }
    border.width: 1
    border.color: "#A98BCEFF"
    z: 110

    opacity: open ? 1 : 0
    scale: open ? 1 : 0.96
    Behavior on opacity { NumberAnimation { duration: 180 } }
    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    signal closed()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            Image {
                source: "qrc:/qt/qml/Celestial/qml/icons/celestial-bluetooth.svg"
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                fillMode: Image.PreserveAspectFit
            }
            Text {
                text: "Bluetooth"
                color: "#F1ECFF"
                font.pixelSize: 18
                font.bold: true
            }
            Item { Layout.fillWidth: true }
            Switch {
                enabled: bluetoothManager.adapterAvailable && !bluetoothManager.busy
                checked: bluetoothManager.bluetoothEnabled
                onToggled: {
                    if (!checked) {
                        if (nearbyBoxOpen)
                            bluetoothManager.stopDiscovery()
                        nearbyBoxOpen = false
                    }
                    bluetoothManager.setBluetoothEnabled(checked)
                }
            }
        }

        // Top Search Button (above paired devices)
        Button {
            id: searchNearbyButton
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            enabled: bluetoothManager.bluetoothEnabled && bluetoothManager.adapterAvailable
            text: "Search for nearby devices"
            onClicked: {
                panel.nearbyBoxOpen = true
                bluetoothManager.startDiscovery()
            }
            background: Rectangle {
                radius: 12
                color: searchNearbyButton.enabled
                       ? (searchNearbyButton.down ? "#7456A5" : "#5A3F83")
                       : "#332F43"
                border.width: 1
                border.color: searchNearbyButton.enabled ? "#A5C6A9FF" : "#4C465F"
            }
            contentItem: Text {
                text: searchNearbyButton.text
                color: searchNearbyButton.enabled ? "#F4EFFD" : "#777187"
                font.pixelSize: 12
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Rectangle {
            visible: bluetoothManager.lastError.length > 0
                     && bluetoothManager.lastError.indexOf("No discovery started") === -1
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            radius: 10
            color: "#55344F"
            border.width: 1
            border.color: "#A26685"
            Text {
                anchors.fill: parent
                anchors.margins: 8
                text: bluetoothManager.lastError
                color: "#F3DDED"
                font.pixelSize: 10
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
        }

        Text {
            visible: savedListView.count > 0
            text: "Paired devices"
            color: "#CFC7DF"
            font.pixelSize: 11
            font.bold: true
        }

        // Saved / Paired Devices
        ListView {
            id: savedListView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: panel.savedDevices()

            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: 94
                radius: 14
                gradient: Gradient {
                    GradientStop { position: 0.0; color: modelData.connected ? "#805C477F" : "#60402D5C" }
                    GradientStop { position: 1.0; color: modelData.connected ? "#503B315F" : "#30251D45" }
                }
                border.width: 1
                border.color: modelData.connected ? "#B99AE7D0" : "#806F9FCC"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 4
                    Text {
                        text: modelData.name || "Unknown device"
                        color: "#F1ECFF"
                        font.pixelSize: 13
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Text {
                        text: bluetoothManager.deviceBusy(modelData.path) ? "Bluetooth operation in progress"
                              : modelData.connected ? "Connected"
                              : "Paired · Disconnected"
                        color: modelData.connected ? "#93E7C4" : "#AAA5BD"
                        font.pixelSize: 10
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Button {
                            visible: !modelData.connected
                            implicitHeight: 28
                            leftPadding: 12
                            rightPadding: 12
                            text: "Connect"
                            font.pixelSize: 11
                            onClicked: bluetoothManager.connectDevice(modelData.path)
                        }
                        Button {
                            visible: modelData.connected
                            implicitHeight: 28
                            leftPadding: 12
                            rightPadding: 12
                            text: "Disconnect"
                            font.pixelSize: 11
                            onClicked: bluetoothManager.disconnectDevice(modelData.path)
                        }
                        Button {
                            implicitHeight: 28
                            leftPadding: 12
                            rightPadding: 12
                            text: "Forget"
                            font.pixelSize: 11
                            onClicked: {
                                selectedDevice = modelData
                                forgetConfirmationOpen = true
                            }
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: savedListView.count === 0
                text: !bluetoothManager.adapterAvailable ? "Bluetooth adapter unavailable"
                      : !bluetoothManager.bluetoothEnabled ? "Bluetooth is disabled"
                      : "No paired devices"
                color: "#AAA5BD"
                font.pixelSize: 12
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Item { Layout.fillWidth: true }
            Button {
                text: "Close"
                onClicked: panel.closed()
            }
        }
    }

    // Dedicated Overlay Box for Nearby Unpaired Devices
    Rectangle {
        visible: nearbyBoxOpen
        anchors.fill: parent
        radius: 26
        color: "#F5181028"
        border.width: 1
        border.color: "#A98BCEFF"
        z: 150

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    color: bluetoothManager.discovering ? "#93E7C4" : "#AAA5BD"
                }
                Text {
                    text: "Available devices"
                    color: "#F1ECFF"
                    font.pixelSize: 16
                    font.bold: true
                    Layout.fillWidth: true
                }
                Button {
                    text: bluetoothManager.discovering ? "Stop" : "Scan again"
                    font.pixelSize: 11
                    leftPadding: 10
                    rightPadding: 10
                    onClicked: {
                        if (bluetoothManager.discovering)
                            bluetoothManager.stopDiscovery()
                        else

bluetoothManager.startDiscovery()
}
}
}
ListView {
id: nearbyListView
Layout.fillWidth: true
Layout.fillHeight: true
clip: true
spacing: 8
model: panel.nearbyBoxOpen ? panel.nearbyDevices() : []
delegate: Rectangle {
required property var modelData
width: ListView.view.width
height: 68
radius: 14
gradient: Gradient {
GradientStop { position: 0.0; color: "#60402D5C" }
GradientStop { position: 1.0; color: "#30251D45" }
}
border.width: 1
border.color: "#806F9FCC"
RowLayout {
anchors.fill: parent
anchors.margins: 10
spacing: 8
ColumnLayout {
Layout.fillWidth: true
spacing: 2
Text {
text: modelData.name || "Unknown device"
color: "#F1ECFF"
font.pixelSize: 13
font.bold: true
elide: Text.ElideRight
Layout.fillWidth: true
}
Text {
text: bluetoothManager.deviceBusy(modelData.path) ? "Pairing…" : "Ready to pair"
color: "#AAA5BD"
font.pixelSize: 10
}
}
Button {
implicitHeight: 30
leftPadding: 12
rightPadding: 12
text: bluetoothManager.deviceBusy(modelData.path) ? "Pairing…" : "Pair"
font.pixelSize: 11
enabled: !bluetoothManager.deviceBusy(modelData.path)
onClicked: {
selectedDevice = modelData
pairingConfirmationOpen = true
}
}
}
}
Text {
anchors.centerIn: parent
visible: nearbyListView.count === 0
text: bluetoothManager.discovering
? "Searching for nearby devices…"
: "No nearby devices found"
color: "#AAA5BD"
font.pixelSize: 12
}
}
RowLayout {
Layout.fillWidth: true
Item { Layout.fillWidth: true }
Button {
text: "Back"
onClicked: {
if (bluetoothManager.discovering)
bluetoothManager.stopDiscovery()
panel.nearbyBoxOpen = false
}
}
}
}
}
Rectangle {
visible: pairingConfirmationOpen
anchors.fill: parent
radius: 26
color: "#F8181028"
z: 200
ColumnLayout {
anchors.fill: parent
anchors.margins: 22
spacing: 12
Text {
text: "Pair " + (selectedDevice.name || "device") + "?"
color: "#F1ECFF"
font.pixelSize: 18
font.bold: true
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
Text {
text: "BlueZ will use the native system pairing agent."
color: "#AAA5BD"
font.pixelSize: 12
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
Item { Layout.fillHeight: true }
RowLayout {
Layout.fillWidth: true
Item { Layout.fillWidth: true }
Button { text: "Cancel"; onClicked: pairingConfirmationOpen = false }
Button {
text: bluetoothManager.deviceBusy(selectedDevice.path) ? "Pairing…" : "Pair"
enabled: !bluetoothManager.deviceBusy(selectedDevice.path)
onClicked: {
bluetoothManager.pairDevice(selectedDevice.path)
pairingConfirmationOpen = false
panel.nearbyBoxOpen = false
}
}
}
}
}
Rectangle {
visible: forgetConfirmationOpen
anchors.fill: parent
radius: 26
color: "#F8181028"
z: 200
ColumnLayout {
anchors.fill: parent
anchors.margins: 22
spacing: 12
Text {
text: "Forget " + (selectedDevice.name || "device") + "?"
color: "#F1ECFF"
font.pixelSize: 18
font.bold: true
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
Text {
text: "This removes the saved pairing. You can pair again later."
color: "#AAA5BD"
font.pixelSize: 12
wrapMode: Text.WordWrap
Layout.fillWidth: true
}
Item { Layout.fillHeight: true }
RowLayout {
Layout.fillWidth: true
Item { Layout.fillWidth: true }
Button { text: "Cancel"; onClicked: forgetConfirmationOpen = false }
Button {
text: "Forget"
onClicked: {
bluetoothManager.forgetDevice(selectedDevice.path)
forgetConfirmationOpen = false
}
}
}
}
}
}
