// Kulaklık sahnesi: yaylanarak gelen ve sallanan simge, ses dalgası yayları,
// sanal hoparlör noktaları ve profil değişiminde halka dalgası + zıplama.
import QtQuick
import QtQuick.Shapes

Item {
    id: s
    required property var renk
    property string simgeFont: ""
    property bool canli: false        // yalnız panel görünürken animasyon çalışır
    property bool surround: false
    property string profil: ""

    width: 300; height: 110
    clip: true
    readonly property real cx: width / 2
    readonly property real cy: height / 2
    readonly property color vurgu: renk.birincil

    // ---- Zamanlayıcı değerleri (yalnız canlıyken akar) ----
    property real t: 0       // 0..1, 1.6 sn: dalga yayları
    NumberAnimation on t { from: 0; to: 1; duration: 1600; loops: Animation.Infinite; running: s.canli }
    property real g: 0       // 0..7, 4.2 sn: hoparlör noktalarının sırayla parlaması
    NumberAnimation on g { from: 0; to: 7; duration: 4200; loops: Animation.Infinite; running: s.canli }
    property real p: 0       // nabız
    SequentialAnimation on p {
        loops: Animation.Infinite; running: s.canli
        NumberAnimation { from: 0; to: 1; duration: 1100; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1; to: 0; duration: 1100; easing.type: Easing.InOutSine }
    }

    // ---- Giriş (yaylanma) ----
    property real giris: 1
    NumberAnimation { id: girisAnim; target: s; property: "giris"; from: 0.6; to: 1; duration: 650; easing.type: Easing.OutBack; easing.overshoot: 2.2 }
    onCanliChanged: if (canli) girisAnim.restart()

    // ---- Profil değişimi: halka + zıplama ----
    property real zipla: 0
    SequentialAnimation {
        id: ziplaAnim
        NumberAnimation { target: s; property: "zipla"; to: -16; duration: 140; easing.type: Easing.OutQuad }
        NumberAnimation { target: s; property: "zipla"; to: 0; duration: 420; easing.type: Easing.OutBounce }
    }
    property real halka: 1   // 0..1, 1 = görünmez
    NumberAnimation { id: halkaAnim; target: s; property: "halka"; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }
    onProfilChanged: if (canli) { ziplaAnim.restart(); halkaAnim.restart(); }

    // ---- Halka dalgası ----
    Rectangle {
        readonly property real d: 40 + s.halka * 150
        x: s.cx - d / 2; y: s.cy - d / 2
        width: d; height: d; radius: d / 2
        color: "transparent"
        border.width: 2.5 * (1 - s.halka) + 0.5
        border.color: Qt.rgba(s.vurgu.r, s.vurgu.g, s.vurgu.b, 0.7 * (1 - s.halka))
        visible: s.halka < 1
    }

    // ---- Ses dalgası yayları (iki yanda 3'er) ----
    Repeater {
        model: 6
        delegate: Shape {
            id: yay
            required property int index
            readonly property int yon: index < 3 ? 1 : -1
            readonly property real faz: ((s.t + (index % 3) / 3) % 1)
            readonly property real r: 36 + faz * 44
            anchors.fill: parent
            opacity: s.canli ? (1 - faz) * 0.75 : 0
            ShapePath {
                strokeWidth: 3
                strokeColor: Qt.rgba(s.renk.yaziRengi.r, s.renk.yaziRengi.g, s.renk.yaziRengi.b, 0.55)
                capStyle: ShapePath.RoundCap
                fillColor: "transparent"
                PathAngleArc {
                    centerX: s.cx; centerY: s.cy
                    radiusX: yay.r; radiusY: yay.r
                    startAngle: yay.yon > 0 ? -32 : 148
                    sweepAngle: 64
                }
            }
        }
    }

    // ---- Sanal hoparlör noktaları ----
    // a: elips üzerindeki açı (derece, 0 = sağ, saat yönü); st: stereo konumu (null = gizli)
    Repeater {
        model: [
            { a: -125, st: 180, on: true },   // ön-sol
            { a: -55,  st: 0,   on: true },   // ön-sağ
            { a: -90,  st: -1,  on: false },  // orta
            { a: 180,  st: -1,  on: false },  // yan-sol
            { a: 0,    st: -1,  on: false },  // yan-sağ
            { a: 125,  st: -1,  on: false },  // arka-sol
            { a: 55,   st: -1,  on: false }   // arka-sağ
        ]
        delegate: Item {
            id: nokta
            required property int index
            required property var modelData
            readonly property bool gorunur: s.surround || modelData.on
            readonly property real ac: (s.surround || modelData.st < 0 ? modelData.a : modelData.st) * Math.PI / 180
            readonly property real k: gorunur ? 1 : 0.25
            readonly property real fark: ((s.g - index) % 7 + 7) % 7
            readonly property real parlak: s.canli && fark < 1.6 ? 1 - fark / 1.6 : 0
            readonly property real boy: ((modelData.a > 90 && modelData.a < 170) || modelData.a === 55 ? 7 : 9) + 3 * parlak + 2 * s.p * (gorunur ? 1 : 0)
            // Konum yalnız hedefe bağlı (her karede değişen değerlere bağlı olmamalı, yoksa Behavior sürekli yeniden başlar)
            x: s.cx + 112 * k * Math.cos(ac)
            y: s.cy + 38 * k * Math.sin(ac)
            opacity: gorunur ? 1 : 0
            Behavior on x { NumberAnimation { duration: 650; easing.type: Easing.InOutCubic } }
            Behavior on y { NumberAnimation { duration: 650; easing.type: Easing.InOutCubic } }
            Behavior on opacity { NumberAnimation { duration: 450 } }
            Rectangle {
                anchors.centerIn: parent
                width: nokta.boy; height: nokta.boy; radius: nokta.boy / 2
                color: nokta.parlak > 0.05 ? Qt.rgba(s.vurgu.r, s.vurgu.g, s.vurgu.b, 0.55 + 0.45 * nokta.parlak)
                                           : Qt.rgba(s.renk.yaziRengi.r, s.renk.yaziRengi.g, s.renk.yaziRengi.b, 0.35 + 0.15 * s.p)
            }
        }
    }

    // ---- Kulaklık simgesi ----
    Item {
        id: ikon
        width: 56; height: 56
        x: s.cx - width / 2
        y: s.cy - height / 2 + s.zipla
        scale: s.giris
        rotation: sallan
        property real sallan: 0
        SequentialAnimation on sallan {
            loops: Animation.Infinite; running: s.canli
            NumberAnimation { from: -4; to: 4; duration: 1400; easing.type: Easing.InOutSine }
            NumberAnimation { from: 4; to: -4; duration: 1400; easing.type: Easing.InOutSine }
        }
        Text {
            anchors.centerIn: parent
            font.family: s.simgeFont; font.pixelSize: 56
            color: s.vurgu; text: "headphones"
        }
    }
}
