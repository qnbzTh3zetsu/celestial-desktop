import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Rectangle {
id: panel
property bool open: false
property string desktopMode: "macos"
property string statusMessage: ""
property bool statusIsError: false
readonly property bool isWin11: desktopMode === "win11"
readonly property int flyoutRadius: isWin11 ? 8 : 24
readonly property int cardRadius: isWin11 ? 6 : 14
readonly property color accentColor: isWin11 ? "#60CDFF" : "#93E7C4"
readonly property color textPrimary: isWin11 ? "#FFFFFF" : "#F3EFFF"
readonly property color textSecondary: isWin11 ? "#B8B8B8" : "#B0A9C9"
readonly property color surfaceCard: isWin11 ? "#353535" : "#3E291F45"
readonly property color surfaceCardUnread: isWin11 ? "#1E60CDFF" : "#4E346158"
readonly property color borderDefault: isWin11 ? "#474747" : "#5C836CB8"
signal closed()
visible: open
width: 386
height: 500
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
Connections {
target: notificationManager
function onErrorOccurred(message) { panel.statusMessage = message; panel.statusIsError = true }
function onDeliveryError(message) { panel.statusMessage = message; panel.statusIsError = true }
function onDoNotDisturbChanged() { dndSwitch.checked = notificationManager.doNotDisturb }
}
Component.onCompleted: {
if (notificationManager.lastError.length > 0) {
statusMessage = notificationManager.lastError
statusIsError = true
}
}
ColumnLayout {
anchors.fill: parent
anchors.margins: 16
spacing: 11
RowLayout {
Layout.fillWidth: true; spacing: 8
Text { text: "Notifications"; color: panel.textPrimary; font.pixelSize: 17; font.bold: true }
Rectangle {
visible: notificationManager.unreadCount > 0
radius: panel.isWin11 ? 4 : 9
color: panel.isWin11 ? "#2860CDFF" : "#3393E7C4"
border.width: 1; border.color: panel.accentColor
implicitWidth: Math.max(20, unreadBadgeLabel.implicitWidth + 10); implicitHeight: 18
Text { id: unreadBadgeLabel; anchors.centerIn: parent; text: String(notificationManager.unreadCount); color: panel.accentColor; font.pixelSize: 10; font.bold: true }
}
Item { Layout.fillWidth: true }
Button {
id: markAllBtn; text: "Mark read"; implicitHeight: 28; leftPadding: 10; rightPadding: 10
enabled: notificationManager.unreadCount > 0
onClicked: { if (notificationManager.markAllRead()) { panel.statusMessage = "All notifications marked read."; panel.statusIsError = false } }
background: Rectangle { radius: panel.isWin11 ? 6 : 9; color: markAllBtn.enabled ? (markAllBtn.hovered ? (panel.isWin11 ? "#424242" : "#543D7A") : (panel.isWin11 ? "#333333" : "#382854")) : "transparent"; border.width: 1; border.color: markAllBtn.enabled ? panel.borderDefault : "transparent" }
contentItem: Text { text: markAllBtn.text; color: markAllBtn.enabled ? panel.textPrimary : panel.textSecondary; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
Button {
id: clearAllBtn; text: "Clear"; implicitHeight: 28; leftPadding: 10; rightPadding: 10
enabled: notificationManager.notifications.length > 0
onClicked: { if (notificationManager.clearAll()) { panel.statusMessage = "Notification history cleared."; panel.statusIsError = false } }
background: Rectangle { radius: panel.isWin11 ? 6 : 9; color: clearAllBtn.enabled ? (clearAllBtn.hovered ? (panel.isWin11 ? "#424242" : "#543D7A") : (panel.isWin11 ? "#333333" : "#382854")) : "transparent"; border.width: 1; border.color: clearAllBtn.enabled ? panel.borderDefault : "transparent" }
contentItem: Text { text: clearAllBtn.text; color: clearAllBtn.enabled ? panel.textPrimary : panel.textSecondary; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
Button {
id: notifCloseBtn; text: "×"; Layout.preferredWidth: 28; Layout.preferredHeight: 28
onClicked: panel.closed()
background: Rectangle { radius: panel.isWin11 ? 6 : 14; color: notifCloseBtn.hovered ? (panel.isWin11 ? "#424242" : "#543D7A") : (panel.isWin11 ? "#333333" : "#352652"); border.width: 1; border.color: panel.borderDefault }
contentItem: Text { text: "×"; color: panel.textPrimary; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
}
Rectangle {
Layout.fillWidth: true; Layout.preferredHeight: 54
radius: panel.cardRadius
color: notificationManager.doNotDisturb ? (panel.isWin11 ? "#2460CDFF" : "#4E346158") : panel.surfaceCard
border.width: 1; border.color: notificationManager.doNotDisturb ? panel.accentColor : panel.borderDefault
RowLayout {
anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 12; spacing: 10
ColumnLayout {
Layout.fillWidth: true; spacing: 1
Text { text: "Do Not Disturb"; color: panel.textPrimary; font.pixelSize: 13; font.bold: true }
Text { text: notificationManager.doNotDisturb ? "Banners silenced" : "Notifications active"; color: notificationManager.doNotDisturb ? panel.accentColor : panel.textSecondary; font.pixelSize: 10 }
}
Switch {
id: dndSwitch; checked: notificationManager.doNotDisturb
onToggled: { if (!notificationManager.setDoNotDisturb(checked)) checked = notificationManager.doNotDisturb }
implicitWidth: 44; implicitHeight: 24
indicator: Rectangle {
implicitWidth: 44; implicitHeight: 24
x: dndSwitch.leftPadding; y: parent.height / 2 - height / 2; radius: 12
color: dndSwitch.checked ? (panel.isWin11 ? "#60CDFF" : "#2D6B5A") : (panel.isWin11 ? "#202020" : "#2E2447")
border.width: 1; border.color: dndSwitch.checked ? panel.accentColor : (panel.isWin11 ? "#8A8A8A" : "#6A5A96")
Rectangle {
x: dndSwitch.checked ? parent.width - width - 4 : 4
anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; radius: 8
color: dndSwitch.checked ? (panel.isWin11 ? "#141414" : "#EFFFF7") : (panel.isWin11 ? "#D0D0D0" : "#C5BCE0")
}
}
}
}
}
ListView {
Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 10
model: notificationManager.notifications
delegate: Rectangle {
id: notifCard
required property var modelData
readonly property bool hasAction: modelData.actionId === "open_calendar" || modelData.actionId === "open_notifications"
width: ListView.view.width; height: hasAction ? 114 : 88
radius: panel.cardRadius
color: modelData.unread ? panel.surfaceCardUnread : panel.surfaceCard
border.width: 1; border.color: modelData.unread ? panel.accentColor : panel.borderDefault
RowLayout {
anchors.fill: parent; anchors.margins: 12; spacing: 10
Rectangle { Layout.fillHeight: true; width: 3; radius: 1.5; color: notifCard.modelData.unread ? panel.accentColor : "transparent" }
Rectangle {
Layout.alignment: Qt.AlignTop; width: 34; height: 34; radius: panel.isWin11 ? 6 : 10
color: panel.isWin11 ? "#2B2B2B" : "#4430225A"; border.width: 1; border.color: panel.borderDefault
Image { anchors.centerIn: parent; width: 20; height: 20; source: "qrc:/qt/qml/Celestial/qml/icons/celestial-notifications.svg"; fillMode: Image.PreserveAspectFit }
}
ColumnLayout {
Layout.fillWidth: true; spacing: 3
RowLayout {
Layout.fillWidth: true; spacing: 6
Text { text: notifCard.modelData.application; color: panel.accentColor; font.pixelSize: 10; font.bold: true; elide: Text.ElideRight }
Text { text: "· " + notifCard.modelData.timestamp; color: panel.textSecondary; font.pixelSize: 9; Layout.fillWidth: true; elide: Text.ElideRight }
}
Text { Layout.fillWidth: true; text: notifCard.modelData.title; color: panel.textPrimary; font.pixelSize: 12; font.bold: true; elide: Text.ElideRight }
Text { Layout.fillWidth: true; text: notifCard.modelData.message; color: panel.textSecondary; font.pixelSize: 11; elide: Text.ElideRight }
Button {
id: notifActionBtn; visible: notifCard.hasAction
text: notifCard.modelData.actionId === "open_calendar" ? "Open Calendar" : "Open Notifications"
implicitHeight: 24; leftPadding: 10; rightPadding: 10
onClicked: notificationManager.activateAction(notifCard.modelData.id)
background: Rectangle { radius: panel.isWin11 ? 5 : 8; color: panel.isWin11 ? (notifActionBtn.hovered ? "#72D3FF" : "#60CDFF") : (notifActionBtn.hovered ? "#694B99" : "#533A7A") }
contentItem: Text { text: notifActionBtn.text; color: panel.isWin11 ? "#111111" : "#F3EFFF"; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
}
Button {
id: dismissBtn; Layout.alignment: Qt.AlignTop; implicitWidth: 24; implicitHeight: 24; text: "×"
onClicked: notificationManager.dismissNotification(notifCard.modelData.id)
background: Rectangle { radius: panel.isWin11 ? 4 : 12; color: dismissBtn.hovered ? (panel.isWin11 ? "#454545" : "#593F80") : "transparent" }
contentItem: Text { text: "×"; color: panel.textSecondary; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
}
}
}
Column {
anchors.centerIn: parent; visible: notificationManager.notifications.length === 0; spacing: 4
Text { anchors.horizontalCenter: parent.horizontalCenter; text: "No new notifications"; color: panel.textPrimary; font.pixelSize: 13; font.bold: true }
Text { anchors.horizontalCenter: parent.horizontalCenter; text: "You’re all caught up"; color: panel.textSecondary; font.pixelSize: 11 }
}
}
Text {
visible: panel.statusMessage.length > 0
Layout.fillWidth: true; Layout.preferredHeight: 20
text: panel.statusMessage
color: panel.statusIsError ? (panel.isWin11 ? "#FF99A4" : "#FFAAA8") : panel.accentColor
font.pixelSize: 10; elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter
}
}
}
