// Dairesel (ya da yarıçaplı) kırpılmış resim. Yüklenemezse durum != Image.Ready kalır.
import QtQuick
import QtQuick.Effects

Item {
    id: y
    property url kaynak
    property real yaricap: Math.min(width, height) / 2
    readonly property int durum: img.status
    readonly property bool hazir: img.status === Image.Ready

    Image {
        id: img
        anchors.fill: parent
        source: y.kaynak
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize.width: Math.max(1, y.width * 2)
        sourceSize.height: Math.max(1, y.height * 2)
        visible: false
        layer.enabled: true
    }
    Rectangle {
        id: maske
        anchors.fill: parent
        radius: y.yaricap
        visible: false
        layer.enabled: true
    }
    MultiEffect {
        anchors.fill: parent
        source: img
        maskEnabled: true
        maskSource: maske
        visible: y.hazir
    }
}
