// Material Symbols simgesi (ligatür). Font Renkler.qml'de yüklenir.
// Açık temada çizgiler kalınlaşır (wght + GRAD), koyu temada ince kalır — zemine göre belirginlik.
import QtQuick

Text {
    property int boyut: 20
    property real dolgu: 0   // FILL ekseni 0..1
    font.family: "Material Symbols Rounded"
    font.pixelSize: boyut
    font.variableAxes: ({ "FILL": dolgu, "wght": Mod.acik ? 560 : 400, "GRAD": Mod.acik ? 150 : 0 })
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
}
