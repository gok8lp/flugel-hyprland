// Caelestia dash/Media.qml: kapak çevresinde dalgasız yay ilerleme, başlık/albüm/sanatçı, kontroller.
import QtQuick
import Quickshell

Item {
    id: m
    property var renk
    property var oyn
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    implicitWidth: 200
    readonly property real boslukYay: 4
    readonly property real kal: 6
    readonly property bool var_: m.oyn && m.oyn.var_

    // Oynatıcı yokken yalnızca soluk simge + "Medya yok"
    Column {
        anchors.centerIn: parent
        visible: !m.var_
        spacing: 10
        Simge { anchors.horizontalCenter: parent.horizontalCenter; text: "music_off"; boyut: 56; color: m.renk.yaziVar; opacity: 0.45 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Medya yok"; color: m.renk.yaziVar; font.pixelSize: 14; opacity: 0.7 }
    }

    Halka {
        visible: m.var_
        anchors.centerIn: kapak
        width: kapak.width + m.boslukYay * 2 + m.kal * 2
        height: width
        renk: m.renk.birincil; izRenk: m.renk.kapYuksek
        kalinlik: m.kal
        baslangic: -90 - 90
        tarama: 180
        deger: m.oyn.ilerleme
    }
    YuvarlakResim {
        id: kapak
        visible: m.var_
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 12 + m.boslukYay + m.kal
        height: width
        kaynak: m.oyn.kapak
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: m.renk.kapYuksek
            visible: !parent.hazir
            Simge { anchors.centerIn: parent; text: "music_note"; boyut: 48; color: m.renk.yaziVar }
        }
    }
    Column {
        id: yazi
        visible: m.var_
        anchors.top: kapak.bottom
        anchors.topMargin: 12
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 20
        spacing: 6
        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: m.oyn.baslik; color: m.renk.birincil; font.pixelSize: 14; font.weight: Font.DemiBold }
        Text { visible: text !== ""; width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: m.oyn.album; color: m.renk.cizgi; font.pixelSize: 11 }
        Text { visible: text !== ""; width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: m.oyn.sanatci; color: m.renk.ikincil; font.pixelSize: 12 }
    }
    Row {
        visible: m.var_
        anchors.top: yazi.bottom
        anchors.topMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8
        Repeater {
            model: [
                { ic: "skip_previous", e: "prev" },
                { ic: "play", e: "pp" },
                { ic: "skip_next", e: "next" }
            ]
            delegate: Rectangle {
                id: d
                required property var modelData
                readonly property bool orta: modelData.e === "pp"
                width: orta ? 48 : 36; height: 36
                radius: orta && !dm.pressed ? 18 : (dm.pressed ? 8 : 18)
                color: orta ? m.renk.birincil : (dm.containsMouse ? m.renk.kapYuksek : "transparent")
                Behavior on radius { NumberAnimation { duration: 120 } }
                Simge {
                    anchors.centerIn: parent
                    text: d.orta ? (m.oyn.caliyor ? "pause" : "play_arrow") : d.modelData.ic
                    boyut: 22; dolgu: 1
                    color: d.orta ? m.renk.uBirincil : m.renk.yaziRengi
                }
                MouseArea {
                    id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const a = m.oyn.aktif; if (!a) return;
                        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/arka-uyut", "coz"]); // donmuş Spotify uyansın (arka-uyut)
                        if (d.modelData.e === "prev") a.previous();
                        else if (d.modelData.e === "next") a.next();
                        else a.togglePlaying();
                    }
                }
            }
        }
    }
}
