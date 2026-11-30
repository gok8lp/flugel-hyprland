// Dairesel / yay ilerleme göstergesi (Caelestia CircularProgress karşılığı).
import QtQuick

Item {
    id: h
    property real deger: 0                 // 0..1
    property color renk: "white"
    property color izRenk: "#333"
    property real kalinlik: 6
    property real baslangic: -90           // derece
    property real tarama: 360              // derece (toplam yay)
    property real gosterilen: deger
    Behavior on gosterilen { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
    onGosterilenChanged: cv.requestPaint()
    onRenkChanged: cv.requestPaint()
    onIzRenkChanged: cv.requestPaint()
    onWidthChanged: cv.requestPaint()
    onHeightChanged: cv.requestPaint()

    Canvas {
        id: cv
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            const c = getContext("2d");
            c.reset();
            const r = Math.min(width, height) / 2 - h.kalinlik / 2;
            const cx = width / 2, cy = height / 2;
            const rad = Math.PI / 180;
            const b = h.baslangic * rad;
            c.lineWidth = h.kalinlik;
            c.lineCap = "round";
            c.strokeStyle = h.izRenk;
            c.beginPath();
            c.arc(cx, cy, r, b, b + h.tarama * rad, false);
            c.stroke();
            const v = Math.max(0, Math.min(1, h.gosterilen));
            if (v > 0.005) {
                c.strokeStyle = h.renk;
                c.beginPath();
                c.arc(cx, cy, r, b, b + h.tarama * v * rad, false);
                c.stroke();
            }
        }
    }
}
