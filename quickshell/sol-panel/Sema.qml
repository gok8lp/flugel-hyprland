// Küçük yerleşim şeması: yuvarlatılmış dikdörtgenlerle çizilmiş mini düzen önizlemesi.
import QtQuick

Item {
    id: s
    property var rects: []
    property bool secili: false
    property color anaRenk: "#f2f2f2"
    property color digerRenk: "#8a8a8a"
    readonly property real gap: 1.5

    Repeater {
        model: s.rects
        delegate: Rectangle {
            required property var modelData
            required property int index
            x: modelData[0] * s.width + (modelData[0] > 0.001 ? s.gap : 0)
            y: modelData[1] * s.height + (modelData[1] > 0.001 ? s.gap : 0)
            width: modelData[2] * s.width - (modelData[0] > 0.001 ? s.gap : 0) - (modelData[0] + modelData[2] < 0.999 ? s.gap : 0)
            height: modelData[3] * s.height - (modelData[1] > 0.001 ? s.gap : 0) - (modelData[1] + modelData[3] < 0.999 ? s.gap : 0)
            radius: 3
            color: index === 0 ? s.anaRenk : s.digerRenk
        }
    }
}
