// Caelestia dash/Calendar.qml: ay gezintisi + haftalık ızgara. Tekerlek = ay, orta tık = bugün.
import QtQuick
import Quickshell

Item {
    id: t
    property var renk
    anchors.fill: parent
    property date gorunen: new Date()
    readonly property int yil: gorunen.getFullYear()
    readonly property int ay: gorunen.getMonth()
    readonly property var aylar: ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"]
    readonly property var gunler: ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"]
    property real kayma: 0
    property real sol: 1
    SystemClock { id: sc; precision: SystemClock.Minutes }
    readonly property date bugun: sc.date

    function git(d) {
        yon = d;
        gecis.restart();
    }
    property int yon: 1
    SequentialAnimation {
        id: gecis
        ParallelAnimation {
            NumberAnimation { target: t; property: "sol"; to: 0; duration: 120 }
            NumberAnimation { target: t; property: "kayma"; to: -14 * t.yon; duration: 120 }
        }
        ScriptAction { script: { t.gorunen = new Date(t.yil, t.ay + t.yon, 1); t.kayma = 14 * t.yon; } }
        ParallelAnimation {
            NumberAnimation { target: t; property: "sol"; to: 1; duration: 220; easing.type: Easing.OutCubic }
            NumberAnimation { target: t; property: "kayma"; to: 0; duration: 220; easing.type: Easing.OutCubic }
        }
    }
    function bugunuGoster() { gorunen = new Date(); }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.MiddleButton
        onClicked: t.bugunuGoster()
        onWheel: w => t.git(w.angleDelta.y > 0 ? -1 : 1)
    }

    Column {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 4

        Item {
            width: parent.width; height: 32
            Rectangle {
                id: sl
                width: 32; height: 32; radius: 16
                color: ml.containsMouse ? Qt.alpha(t.renk.birincil, 0.12) : "transparent"
                Simge { anchors.centerIn: parent; text: "chevron_left"; boyut: 20; color: t.renk.birincil }
                MouseArea { id: ml; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.git(-1) }
            }
            Rectangle {
                anchors.left: sl.right; anchors.right: sr.left; anchors.margins: 4
                height: 32
                radius: mb.pressed ? 8 : 16
                Behavior on radius { NumberAnimation { duration: 120 } }
                color: mb.containsMouse ? Qt.alpha(t.renk.birincil, 0.12) : "transparent"
                Text {
                    anchors.centerIn: parent
                    text: t.aylar[t.ay] + " " + t.yil
                    color: t.renk.birincil
                    font.pixelSize: 15; font.weight: Font.DemiBold
                    opacity: t.sol
                    transform: Translate { x: t.kayma }
                }
                MouseArea { id: mb; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.bugunuGoster() }
            }
            Rectangle {
                id: sr
                anchors.right: parent.right
                width: 32; height: 32; radius: 16
                color: mr.containsMouse ? Qt.alpha(t.renk.birincil, 0.12) : "transparent"
                Simge { anchors.centerIn: parent; text: "chevron_right"; boyut: 20; color: t.renk.birincil }
                MouseArea { id: mr; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.git(1) }
            }
        }

        Row {
            width: parent.width
            Repeater {
                model: t.gunler
                delegate: Text {
                    required property string modelData
                    required property int index
                    width: parent.width / 7; height: 22
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    text: modelData
                    color: index >= 5 ? t.renk.ucuncul : t.renk.ikincil
                    font.pixelSize: 11; font.weight: Font.Medium
                }
            }
        }

        Grid {
            id: izgara
            width: parent.width
            columns: 7
            readonly property real hucre: width / 7
            readonly property real satir: Math.max(22, Math.min(32, (t.height - 32 - 32 - 22 - 12) / 6))
            // Pazartesi başlangıçlı ilk hücre
            readonly property date ilk: {
                const bir = new Date(t.yil, t.ay, 1);
                const kayik = (bir.getDay() + 6) % 7;
                return new Date(t.yil, t.ay, 1 - kayik);
            }
            opacity: t.sol
            transform: Translate { x: t.kayma }
            Repeater {
                model: 42
                delegate: Item {
                    required property int index
                    readonly property date gun: new Date(izgara.ilk.getFullYear(), izgara.ilk.getMonth(), izgara.ilk.getDate() + index)
                    readonly property bool buAy: gun.getMonth() === t.ay
                    readonly property bool bugunMu: gun.getDate() === t.bugun.getDate() && gun.getMonth() === t.bugun.getMonth() && gun.getFullYear() === t.bugun.getFullYear()
                    width: izgara.hucre; height: izgara.satir
                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height); height: width; radius: width / 2
                        color: parent.bugunMu ? t.renk.birincil : "transparent"
                    }
                    Text {
                        anchors.centerIn: parent
                        text: parent.gun.getDate()
                        font.pixelSize: 13
                        font.weight: parent.bugunMu ? Font.Bold : Font.Normal
                        color: parent.bugunMu ? t.renk.uBirincil : (parent.buAy ? t.renk.yaziRengi : Qt.alpha(t.renk.cizgi, 0.6))
                    }
                }
            }
        }
    }
}
