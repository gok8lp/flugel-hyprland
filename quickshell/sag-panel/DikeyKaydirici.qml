// Dikey kaydırıcı: yukarı sürükle = artır. Fare tekerleği de değeri değiştirir.
import QtQuick

Item {
    id: k
    property real deger: 0          // 0..1
    property color doluRenk: "white"
    property color izRenk: "#333"
    property color yaziRengi: "white"
    property string simge: ""       // küçük emoji/etiket
    readonly property bool basili: ma.pressed
    signal degisti(real yeni)       // kullanıcı değiştirdiğinde

    function ayarla(y) {
        const v = Math.max(0, Math.min(1, 1 - y / iz.height));
        k.deger = v;
        k.degisti(v);
    }

    Column {
        anchors.fill: parent
        spacing: 6

        // Material Symbols simgesi (emoji yerine)
        FontLoader { id: simgeFont; source: "MaterialSymbolsRounded.ttf" }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: k.simge
            font.family: simgeFont.name
            font.pixelSize: 20
            color: k.yaziRengi
            renderType: Text.NativeRendering
        }

        // Kaydırıcı izi
        Rectangle {
            id: iz
            width: 26
            height: parent.height - 18 * 2 - 12 - 16
            anchors.horizontalCenter: parent.horizontalCenter
            radius: width / 2
            color: k.izRenk
            clip: true

            // Dolgu
            Rectangle {
                width: parent.width
                height: parent.height * k.deger
                anchors.bottom: parent.bottom
                radius: parent.radius
                color: k.doluRenk
                Behavior on height { enabled: !ma.pressed; NumberAnimation { duration: 120 } }
            }

            MouseArea {
                id: ma
                anchors.fill: parent
                onPressed: m => k.ayarla(m.y)
                onPositionChanged: m => { if (pressed) k.ayarla(m.y) }
                onWheel: w => {
                    const v = Math.max(0, Math.min(1, k.deger + (w.angleDelta.y > 0 ? 0.03 : -0.03)));
                    k.deger = v;
                    k.degisti(v);
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.round(k.deger * 100)
            font.pixelSize: 13
            color: k.yaziRengi
        }
    }
}
