import QtQuick
import QtQuick.Shapes

Item {
    id: root
    required property color color
    required property color overlayColor
    required property list<point> points
    property int strokeWidth: 4

    Rectangle {
        anchors.fill: parent
        color: root.overlayColor
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.color
            strokeWidth: root.strokeWidth
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            startX: root.points.length > 0 ? root.points[0].x : 0
            startY: root.points.length > 0 ? root.points[0].y : 0
            PathPolyline {
                path: root.points
            }
        }
    }
}
