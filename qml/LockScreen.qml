import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: lockRoot
    property bool locked: false
    property string wallpaperSource: "qrc:/qt/qml/Celestial/qml/wallpapers/celestial-cosmic-glass.svg"
    property var currentTime: new Date()
    property string langCode: "en"
    property string placeholderPassword: "Enter password…"
    property string hintLabel: "Celestial OS 1.0 · Press Enter to unlock"
    property string badPasswordLabel: "Incorrect password — try again"
    property string emptyPasswordLabel: "Enter your password to unlock"
    property string errorText: ""

    visible: locked || opacity > 0.01
    anchors.fill: parent
    color: "#070510"
    z: 9999
    opacity: locked ? 1.0 : 0.0
    scale: locked ? 1.0 : 1.04

    Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

    onLockedChanged: {
        if (locked) {
            errorText = ""
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
    }

    function attemptUnlock() {
        if (passwordInput.text.length === 0) {
            errorText = emptyPasswordLabel
            shakeAnim.start()
            return
        }
        if (powerBatteryManager.verifyPassword(passwordInput.text)) {
            errorText = ""
            passwordInput.text = ""
            locked = false
        } else {
            errorText = badPasswordLabel
            passwordInput.text = ""
            shakeAnim.start()
        }
    }

    // Active Theme Wallpaper
    Image {
        anchors.fill: parent
        source: lockRoot.wallpaperSource
        fillMode: Image.PreserveAspectCrop
    }

    // Frosted Cosmic Glass Veil
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#78100A22" }
            GradientStop { position: 0.5; color: "#880B0718" }
            GradientStop { position: 1.0; color: "#B806040E" }
        }
    }

    // Top Status Pill (Wi-Fi + Battery)
    Rectangle {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 20
        anchors.rightMargin: 24
        height: 36
        width: statusRow.implicitWidth + 24
        radius: 18
        color: "#661B1532"
        border.width: 1
        border.color: "#559D84D8"

        RowLayout {
            id: statusRow
            anchors.centerIn: parent
            spacing: 12

            Text {
                text: wifiManager.wifiEnabled
                      ? (wifiManager.connectedNetwork.length > 0 ? "Wi-Fi · " + wifiManager.connectedNetwork : "Wi-Fi")
                      : "Wi-Fi Off"
                color: "#E8E6F5"
                font.pixelSize: 12
                font.bold: true
            }

            Rectangle { width: 1; height: 14; color: "#559D84D8" }

            Text {
                text: (powerBatteryManager.charging ? "⚡ " : "") + powerBatteryManager.statusText
                color: powerBatteryManager.lowBattery ? "#FF8FB1" : "#93E7C4"
                font.pixelSize: 12
                font.bold: true
            }
        }
    }

    // Center Clock + Liquid Glass Unlock Card
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 24
        width: Math.min(parent.width - 48, 420)

        // Giant Cosmic Clock & Date
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDateTime(lockRoot.currentTime, "h:mm")
                color: "#F7F4FF"
                font.pixelSize: 84
                font.bold: true
                font.letterSpacing: -2
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDateTime(lockRoot.currentTime, "dddd, MMMM d")
                color: "#93E7C4"
                font.pixelSize: 18
                font.bold: true
                font.letterSpacing: 0.6
            }
        }

        // Liquid Glass User Auth Card
        Rectangle {
            id: authCard
            Layout.fillWidth: true
            Layout.preferredHeight: errorText.length > 0 ? 236 : 212
            radius: 26
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#CC231B3E" }
                GradientStop { position: 1.0; color: "#D8130E24" }
            }
            border.width: 1
            border.color: errorText.length > 0 ? "#FF8FB1" : "#709D84D8"

            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: authCard; property: "x"; to: authCard.x - 10; duration: 55 }
                NumberAnimation { target: authCard; property: "x"; to: authCard.x + 10; duration: 55 }
                NumberAnimation { target: authCard; property: "x"; to: authCard.x - 6; duration: 50 }
                NumberAnimation { target: authCard; property: "x"; to: authCard.x; duration: 50 }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 12

                // Cosmic User Avatar
                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: 58
                    height: 58
                    radius: 29
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#6E4BB8" }
                        GradientStop { position: 1.0; color: "#34225C" }
                    }
                    border.width: 2
                    border.color: "#93E7C4"

                    Text {
                        anchors.centerIn: parent
                        text: "✦"
                        color: "#93E7C4"
                        font.pixelSize: 26
                        font.bold: true
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: powerBatteryManager.currentUserName
                    color: "#F5F2FF"
                    font.pixelSize: 17
                    font.bold: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 13
                        color: "#55120D22"
                        border.width: 1
                        border.color: passwordInput.activeFocus ? "#93E7C4" : "#66836CB8"

                        TextField {
                            id: passwordInput
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 10
                            placeholderText: lockRoot.placeholderPassword
                            placeholderTextColor: "#8E87A8"
                            color: "#F5F2FF"
                            font.pixelSize: 14
                            echoMode: TextInput.Password
                            background: Item {}
                            Keys.onReturnPressed: lockRoot.attemptUnlock()
                            Keys.onEnterPressed: lockRoot.attemptUnlock()
                        }
                    }

                    Button {
                        id: unlockBtn
                        implicitWidth: 44
                        implicitHeight: 42
                        onClicked: lockRoot.attemptUnlock()
                        background: Rectangle {
                            radius: 13
                            color: unlockBtn.down ? "#57B894" : "#3A7A65"
                            border.width: 1
                            border.color: "#93E7C4"
                        }
                        contentItem: Text {
                            text: "→"
                            color: "#F3FFF9"
                            font.pixelSize: 18
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                Text {
                    visible: lockRoot.errorText.length > 0
                    Layout.alignment: Qt.AlignHCenter
                    text: lockRoot.errorText
                    color: "#FF8FB1"
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: lockRoot.hintLabel
            color: "#9E97B8"
            font.pixelSize: 11
        }
    }
}
