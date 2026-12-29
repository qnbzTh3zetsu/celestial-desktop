import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    id: root
    required property var targetWindow
    spacing: 6
    z: 999

    readonly property bool isMax: targetWindow && targetWindow.visibility === Window.Maximized

    // Minimize / Hide
    Button {
        id: minBtn
        implicitWidth: 30
        implicitHeight: 28
        onClicked: {
            if (!root.targetWindow) return
            if (root.targetWindow.visibility === Window.FullScreen)
                root.targetWindow.visible = false
            else
                root.targetWindow.showMinimized()
        }
        background: Rectangle {
            radius: 9
            color: minBtn.hovered ? "#583E7A" : "#3B2954"
            border.width: 1
            border.color: minBtn.hovered ? "#93E7C4" : "#6D5696"
        }
        contentItem: Text {
            text: "–"
            color: "#F1ECFF"
            font.pixelSize: 14
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Maximize / Restore
    Button {
        id: maxBtn
        implicitWidth: 30
        implicitHeight: 28
        onClicked: {
            if (!root.targetWindow) return
            if (root.isMax)
                root.targetWindow.showNormal()
            else
                root.targetWindow.showMaximized()
        }
        background: Rectangle {
            radius: 9
            color: maxBtn.hovered ? "#583E7A" : "#3B2954"
            border.width: 1
            border.color: maxBtn.hovered ? "#93E7C4" : "#6D5696"
        }
        contentItem: Text {
            text: root.isMax ? "❐" : "□"
            color: "#F1ECFF"
            font.pixelSize: 12
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Close
    Button {
        id: closeBtn
        implicitWidth: 30
        implicitHeight: 28
        onClicked: {
            if (root.targetWindow)
                root.targetWindow.close()
        }
        background: Rectangle {
            radius: 9
            color: closeBtn.hovered ? "#8A3B5E" : "#4A2644"
            border.width: 1
            border.color: closeBtn.hovered ? "#FF8FB1" : "#8C5275"
        }
        contentItem: Text {
            text: "×"
            color: "#FFEAF1"
            font.pixelSize: 15
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }
}
