// Caelestia dash/Resources.qml: CPU / RAM / disk halkaları.
import QtQuick

Item {
    id: k
    property var renk
    property var sistem
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    implicitWidth: 56 + 32

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 16
        readonly property real boy: 56
        spacing: (height - 3 * boy) / 2
        Repeater {
            model: [
                { ic: "memory", v: k.sistem.cpu, c: k.renk.birincil },
                { ic: "memory_alt", v: k.sistem.ram, c: k.renk.ucuncul },
                { ic: "hard_disk", v: k.sistem.disk, c: k.renk.ikincil }
            ]
            delegate: Halka {
                required property var modelData
                width: parent.boy; height: parent.boy
                deger: modelData.v
                renk: modelData.c
                izRenk: k.renk.kapYuksek
                kalinlik: 6
                Simge { anchors.centerIn: parent; text: parent.modelData.ic; boyut: Math.min(26, parent.width * 0.5); color: parent.modelData.c }
            }
        }
    }
}
