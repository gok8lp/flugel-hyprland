// Caelestia dash/User.qml düzeni: solda avatar, sağda dikey bilgi yığını (çakışma yok).
import QtQuick

Item {
    id: p
    property var renk
    property var sistem
    property var ayar
    anchors.fill: parent
    anchors.margins: 16

    // Avatar (daire)
    Item {
        id: pfp
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(p.height * 0.7, p.width * 0.46)
        height: width

        Rectangle { anchors.fill: parent; radius: width / 2; color: p.renk.kapYuksek }
        Simge {
            anchors.centerIn: parent
            visible: !foto.hazir
            text: "person_add"; boyut: 44; dolgu: 1
            color: p.renk.yaziVar
        }
        YuvarlakResim { id: foto; anchors.fill: parent; kaynak: p.ayar.profilKaynak }

        // Üstüne gelince değiştir düğmesi
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: Qt.rgba(0, 0, 0, foto.hazir ? 0.4 : 0)
            opacity: ma.containsMouse ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.62; height: width
                rotation: 45
                radius: width * 0.28
                color: p.renk.birincil
                scale: ma.pressed ? 0.9 : (ma.containsMouse ? 1 : 0.7)
                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
            }
            Simge {
                anchors.centerIn: parent
                text: "edit"; boyut: 26
                color: p.renk.uBirincil
                scale: ma.pressed ? 0.9 : (ma.containsMouse ? 1 : 0.7)
                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
            }
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: p.ayar.sec_()
        }
    }

    // Sağda dikey yığın: kullanıcı adı, OS, WM, uptime (hiçbiri avatarla çakışmaz)
    Column {
        id: bilgi
        anchors.left: pfp.right
        anchors.leftMargin: 16
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 9
        Text {
            width: parent.width
            text: p.sistem.kullanici
            color: p.renk.birincil
            font.pixelSize: 20; font.weight: Font.Bold
            elide: Text.ElideRight
        }
        Repeater {
            model: [
                { ic: "terminal", t: p.sistem.os, c: p.renk.birincil },
                { ic: "select_window", t: p.sistem.wm, c: p.renk.ikincil },
                { ic: "clock_arrow_up", t: p.sistem.uptimeKisa, c: p.renk.ucuncul }
            ]
            delegate: Row {
                id: sat
                required property var modelData
                width: bilgi.width
                spacing: 8
                Simge { id: sIc; anchors.verticalCenter: parent.verticalCenter; text: sat.modelData.ic; boyut: 18; dolgu: 1; color: sat.modelData.c }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: sat.width - sIc.width - sat.spacing
                    text: sat.modelData.t
                    color: p.renk.yaziRengi
                    font.pixelSize: 13
                    elide: Text.ElideRight
                }
            }
        }
    }
}
