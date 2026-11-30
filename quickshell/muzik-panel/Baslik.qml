// Kayan yazı: metin sığıyorsa sabit, sığmıyorsa döngülü yatay kayar (baş/sonda kısa bekleme).
import QtQuick

Item {
    id: b
    property string text: ""
    property color color: "white"
    property int pixelSize: 15
    property bool bold: false
    readonly property real bosluk: 36
    readonly property bool kayiyor: ilk.implicitWidth > width + 0.5
    implicitHeight: ilk.implicitHeight
    clip: true

    Text {
        id: ilk
        text: b.text; color: b.color; font.pixelSize: b.pixelSize; font.bold: b.bold
        wrapMode: Text.NoWrap
        x: 0
    }
    // Döngü için ikinci kopya, ilkinin hemen ardında
    Text {
        text: b.text; color: b.color; font.pixelSize: b.pixelSize; font.bold: b.bold
        wrapMode: Text.NoWrap
        visible: b.kayiyor
        x: ilk.x + ilk.implicitWidth + b.bosluk
    }

    SequentialAnimation {
        id: anim
        running: b.kayiyor && b.visible
        loops: Animation.Infinite
        PauseAnimation { duration: 1800 }
        NumberAnimation {
            target: ilk; property: "x"
            from: 0; to: -(ilk.implicitWidth + b.bosluk)
            duration: Math.max(1, (ilk.implicitWidth + b.bosluk) * 30)
            easing.type: Easing.Linear
        }
    }
    // Kayma durunca (sığar hale gelince / metin değişince) başa dön
    onKayiyorChanged: if (!kayiyor) ilk.x = 0
    onTextChanged: { ilk.x = 0; if (kayiyor) anim.restart(); }
}
