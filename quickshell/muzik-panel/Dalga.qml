// Dalgalı ilerleme çubuğu (Dux arayüzündeki M3WaveProgress/DSeekbar görünümünün bağımsız uyarlaması).
// Çalarken akan dalga, duraklayınca düzleşir; konum yumuşak ilerler; sürüklerken tutamak daralıp uzar.
// Gölgelendirici (dalga.frag.qsb) Dux'un derlenmiş wave_progress gölgelendiricisinin kopyasıdır.
import QtQuick

Item {
    id: d
    property real oran: 0            // 0..1 gerçek konum
    property bool caliyor: false     // true: dalga akar, false: düz çizgi
    property bool surukleniyor: false
    property color vurgu: "#dabce6"
    property color iz: "#2a242c"

    // Tutamak kenarlardan yarı genişliği kadar içeride durur; iz bu aralığa eşlenir
    property real tutamakGenislik: surukleniyor ? 4 : 12
    property real tutamakYukseklik: surukleniyor ? 20 : 12
    Behavior on tutamakGenislik { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on tutamakYukseklik { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    // Yumuşak konum geçişi (konum 500 ms'de bir güncellenir); sürüklerken anında izle
    property real gosterilen: oran
    Behavior on gosterilen {
        enabled: !d.surukleniyor
        NumberAnimation { duration: 500; easing.type: Easing.Linear }
    }

    // Duraklayınca dalga genliği yumuşakça sıfırlanır
    property real genlik: caliyor ? 1.6 : 0
    Behavior on genlik { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    property real faz: 0

    readonly property real ic: tutamakGenislik / 2
    readonly property real yol: Math.max(1, width - ic * 2)

    FrameAnimation {
        running: d.visible && (d.caliyor || d.genlik > 0)
        onTriggered: if (d.caliyor) d.faz = (d.faz + 0.03 * frameTime * 60) % 6.28318530718
    }

    ShaderEffect {
        anchors.fill: parent
        blending: true
        readonly property real widthPx: width
        readonly property real heightPx: height
        readonly property real value: width > 0 ? (d.ic + d.gosterilen * d.yol) / width : 0
        readonly property real actualValue: value
        readonly property real phase: d.faz
        readonly property real ampPx: d.genlik
        readonly property real wavelengthPx: 20
        readonly property real lineWidthPx: 3
        readonly property real showActual: 0.0
        readonly property color fillColor: d.vurgu
        readonly property color trackColor: Qt.rgba(d.vurgu.r, d.vurgu.g, d.vurgu.b, 0.28)
        readonly property color playheadColor: d.vurgu
        readonly property color actualColor: Qt.rgba(d.vurgu.r, d.vurgu.g, d.vurgu.b, 0.55)
        readonly property real showHandle: 1.0
        readonly property real handleWidthPx: d.tutamakGenislik
        readonly property real handleHeightPx: d.tutamakYukseklik
        readonly property color handleColor: d.vurgu
        readonly property real handleGapPx: 0
        fragmentShader: Qt.resolvedUrl("dalga.frag.qsb")
    }
}
