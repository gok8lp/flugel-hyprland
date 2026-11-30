import QtQuick

Canvas {
    id: root
    property color color: "#ffffff"
    property real dashLength: 8
    property real gapLength: 4
    property real borderWidth: 1

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onColorChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.strokeStyle = root.color;
        ctx.lineWidth = root.borderWidth;
        ctx.setLineDash([root.dashLength, root.gapLength]);
        const half = root.borderWidth / 2;
        ctx.strokeRect(half, half, Math.max(0, width - root.borderWidth), Math.max(0, height - root.borderWidth));
    }
}
