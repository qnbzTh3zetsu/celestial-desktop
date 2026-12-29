import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: panel

    property bool open: false
    property bool findOtherDevicesOpen: false
    property bool pairingConfirmationOpen: false
    property bool forgetConfirmationOpen: false
    property var selectedDevice: ({})

    function visibleDevices() {
        var list = bluetoothManager.devices || []
        if (findOtherDevicesOpen || bluetoothManager.discovering)
            return list
        var saved = []
        for (var i = 0; i < list.length; i++) {
            if (list[i].paired)
                saved.push(list[i])
        }
        return saved
    }

    onOpenChanged: {
        if (!open) {
            if (bluetoothManager.discovering)
                bluetoothManager.stopDiscovery()
            findOtherDevicesOpen = false
            pairingConfirmationOpen = false
            forgetConfirmationOpen = false
        }
    }

    visible: open
    width: 360
    height: 440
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
                        if (bluetoothManager.discovering)
                            bluetoothManager.stopDiscovery()
                        findOtherDevicesOpen = false
                    }
                    bluetoothManager.setBluetoothEnabled(checked)
                }
            }
        }

        Rectangle {
            visible: bluetoothManager.lastError.length > 0
            Layout.fillWidth: true
            Layout.preferredHeight: 40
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

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 54
            radius: 14
            gradient: Gradient {
                GradientStop { position: 0.0; color: bluetoothManager.discovering ? "#805C477F" : "#60402D5C" }
                GradientStop { position: 1.0; color: bluetoothManager.discovering ? "#503B315F" : "#30251D45" }
            }
            border.width: 1
            border.color: "#806F9FCC"

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8
                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    color: bluetoothManager.discovering ? "#93E7C4" : bluetoothManager.bluetoothEnabled ? "#C7B4FF" : "#AAA5BD"
                }
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: !bluetoothManager.adapterAvailable ? "Bluetooth adapter unavailable"
                          : bluetoothManager.busy ? "Bluetooth operation in progress"
                          : !bluetoothManager.bluetoothEnabled ? "Bluetooth disabled"
                          : bluetoothManager.discovering ? "Searching for nearby devices…"
                          : findOtherDevicesOpen ? "Showing nearby devices"
                          : "Saved devices"
                    color: "#DDD5EE"
                    font.pixelSize: 12
                }
                Button {
                    text: bluetoothManager.discovering ? "Stop" : "Find other devices"
                    font.pixelSize: 11
                    leftPadding: 10
                    rightPadding: 10
                    enabled: bluetoothManager.bluetoothEnabled && bluetoothManager.adapterAvailable
                    onClicked: {
                        if (bluetoothManager.discovering) {
                            bluetoothManager.stopDiscovery()
                        } else {
                            findOtherDevicesOpen = true
                            bluetoothManager.startDiscovery()
                        }
                    }
                }
            }
        }

        ListView {
            id: deviceListView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: panel.visibleDevices()

            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: 82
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
                    Text {
                        text: modelData.name || "Unknown device"
                        color: "#F1ECFF"
                        font.pixelSize: 13
                        font.bold: true
                    }
                    Text {
                        text: bluetoothManager.deviceBusy(modelData.path) ? "Bluetooth operation in progress"
                              : modelData.connected ? "Connected"
                              : modelData.paired ? "Paired · Disconnected"
                              : "Available"
                        color: modelData.connected ? "#93E7C4" : "#AAA5BD"
                        font.pixelSize: 10
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Button {
                            visible: !modelData.paired
                            text: bluetoothManager.deviceBusy(modelData.path) ? "Pairing…" : "Pair"
                            enabled: !bluetoothManager.deviceBusy(modelData.path)
                            onClicked: {
                                selectedDevice = modelData
                                pairingConfirmationOpen = true
                            }
                        }
                        Button {
                            visible: modelData.paired && !modelData.connected
                            text: "Connect"
                            onClicked: bluetoothManager.connectDevice(modelData.path)
                        }
                        Button {
                            visible: modelData.connected
                            text: "Disconnect"
                            onClicked: bluetoothManager.disconnectDevice(modelData.path)
                        }
                        Button {
                            visible: modelData.paired
                            text: "Forget"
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
                visible: deviceListView.count === 0
                text: !bluetoothManager.adapterAvailable ? "Bluetooth adapter unavailable"
                      : !bluetoothManager.bluetoothEnabled ? "Bluetooth is disabled"
                      : bluetoothManager.discovering ? "Searching for devices…"
                      : findOtherDevicesOpen ? "No nearby devices found"
                      : "No paired devices yet"
                color: "#AAA5BD"
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Button {
                visible: findOtherDevicesOpen && !bluetoothManager.discovering
                text: "Hide other devices"
                font.pixelSize: 11
                leftPadding: 10
                rightPadding: 10
                onClicked: findOtherDevicesOpen = false
            }
            Item { Layout.fillWidth: true }
            Button {
                text: "Close"
                onClicked: panel.closed()
            }
        }
    }

    Rectangle {
        visible: pairingConfirmationOpen
        anchors.fill: parent
        radius: 26
        color: "#F0181028"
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
Text {
visible: bluetoothManager.lastError.length > 0
text: bluetoothManager.lastError
color: "#D98BA7"
font.pixelSize: 11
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
onClicked: bluetoothManager.pairDevice(selectedDevice.path)
}
}
}
}
Rectangle {
visible: forgetConfirmationOpen
anchors.fill: parent
radius: 26
color: "#F0181028"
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
