import QtQuick

Rectangle {
    id: root
    required property var clientDimensions

    property color colBackground: Qt.rgba(0.07, 0.07, 0.08, 0.9)
    property color colForeground: "#ddffffff"
    property bool showLabel: true
    property bool targeted: false
    property color borderColor
    property color fillColor: "transparent"
    property string text: ""
    property real textPadding: 10

    z: 2
    color: fillColor
    border.color: borderColor
    border.width: targeted ? 4 : 2
    radius: Tema.windowRounding
    visible: opacity > 0

    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on opacity { NumberAnimation { duration: 120 } }

    x: clientDimensions.at[0]
    y: clientDimensions.at[1]
    width: clientDimensions.size[0]
    height: clientDimensions.size[1]

    Rectangle {
        visible: root.showLabel && root.text !== ""
        anchors {
            top: parent.top
            left: parent.left
            topMargin: root.textPadding
            leftMargin: root.textPadding
        }
        radius: 10
        color: root.colBackground
        border.width: 1
        border.color: Tema.colOutlineVariant
        implicitWidth: regionText.implicitWidth + 20
        implicitHeight: regionText.implicitHeight + 10

        Text {
            id: regionText
            anchors.centerIn: parent
            text: root.text
            color: root.colForeground
            font.pixelSize: 12
        }
    }
}
