// Caelestia dash/DateTime.qml: dikey saat / •••  / dakika.
import QtQuick
import Quickshell

Item {
    id: s
    property var renk
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    implicitWidth: 110
    SystemClock { id: sc; precision: SystemClock.Minutes }
    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: -10
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(sc.date, "HH")
            color: s.renk.ikincil
            font.pixelSize: 38; font.weight: Font.DemiBold; font.family: "Rubik"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "•••"
            color: s.renk.birincil
            font.pixelSize: 24
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(sc.date, "mm")
            color: s.renk.ikincil
            font.pixelSize: 38; font.weight: Font.DemiBold; font.family: "Rubik"
        }
    }
}
