// Sevimli, özgün bir blob karakter: hafifçe sallanır, göz kırpar. Tıklanınca "tiklandi" sinyali verir.
import QtQuick
import Quickshell

Item {
    id: c
    property color govdeRengi: "#dabce6"
    property color koyu: "#100d11"
    signal tiklandi()
    property bool gozAcik: true
    property bool fareUstunde: ma.containsMouse
    // 2026-11-27 Claude: panel kapalıyken animasyon durur (boşta %8 işlemci yiyordu)
    property bool etkin: true

    // Kullanıcının kendi resmi varsa blob yerine o gösterilir: ~/Pictures/panel-karakter-seffaf.gif
    AnimatedImage {
        id: resim
        anchors.centerIn: parent
        width: parent.width + 10; height: parent.height
        source: "file://" + Quickshell.env("HOME") + "/Pictures/panel-karakter-seffaf.gif"
        fillMode: Image.PreserveAspectFit
        smooth: true; playing: c.etkin
        visible: status === Image.Ready
        scale: c.fareUstunde ? 1.1 : 1.0
        Behavior on scale { NumberAnimation { duration: 150 } }
        SequentialAnimation on anchors.verticalCenterOffset {
            loops: Animation.Infinite
            running: c.etkin
            NumberAnimation { from: 0; to: -4; duration: 900; easing.type: Easing.InOutSine }
            NumberAnimation { from: -4; to: 0; duration: 900; easing.type: Easing.InOutSine }
        }
    }

    // Gövde (hafif nefes alma / sallanma)
    Item {
        id: govde
        visible: resim.status !== Image.Ready
        anchors.centerIn: parent
        width: 56; height: 56
        SequentialAnimation on y {
            loops: Animation.Infinite
            running: c.etkin
            NumberAnimation { from: 0; to: -4; duration: 900; easing.type: Easing.InOutSine }
            NumberAnimation { from: -4; to: 0; duration: 900; easing.type: Easing.InOutSine }
        }
        scale: c.fareUstunde ? 1.1 : 1.0
        Behavior on scale { NumberAnimation { duration: 150 } }

        // Kulaklar
        Rectangle { x: 6; y: -6; width: 16; height: 18; radius: 5; rotation: -15; color: c.govdeRengi }
        Rectangle { x: 34; y: -6; width: 16; height: 18; radius: 5; rotation: 15; color: c.govdeRengi }
        // Yüz
        Rectangle { anchors.fill: parent; radius: 24; color: c.govdeRengi }
        // Gözler
        Rectangle { x: 14; y: 20; width: 8; height: c.gozAcik ? 12 : 2; radius: 4; color: c.koyu }
        Rectangle { x: 34; y: 20; width: 8; height: c.gozAcik ? 12 : 2; radius: 4; color: c.koyu }
        // Yanaklar
        Rectangle { x: 8; y: 36; width: 9; height: 5; radius: 3; color: c.koyu; opacity: 0.18 }
        Rectangle { x: 39; y: 36; width: 9; height: 5; radius: 3; color: c.koyu; opacity: 0.18 }
        // Ağız
        Text { x: 22; y: 33; text: c.fareUstunde ? "o" : "ᴗ"; font.pixelSize: 14; color: c.koyu }
    }

    // Göz kırpma zamanlayıcısı
    Timer {
        interval: 2800; running: c.etkin; repeat: true
        onTriggered: { c.gozAcik = false; acKapa.start(); interval = 2000 + Math.random() * 3000 }
    }
    Timer { id: acKapa; interval: 140; onTriggered: c.gozAcik = true }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: c.tiklandi()
    }
}
