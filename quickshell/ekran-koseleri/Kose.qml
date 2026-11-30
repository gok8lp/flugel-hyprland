import QtQuick
import Quickshell
import Quickshell.Wayland

// Ekranın bir dış köşesini siyah ve kavisli gösteren, tıklamaları engellemeyen katman.
PanelWindow {
    id: kose
    property bool ust: true
    property bool sol: true
    property int yaricap: 22

    anchors.top: ust
    anchors.bottom: !ust
    anchors.left: sol
    anchors.right: !sol
    implicitWidth: yaricap
    implicitHeight: yaricap
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ekran-koseleri"
    mask: Region {}

    Canvas {
        anchors.fill: parent
        onPaint: {
            const c = getContext("2d");
            const r = width;
            c.reset();
            c.fillStyle = "black";
            c.fillRect(0, 0, r, r);
            c.globalCompositeOperation = "destination-out";
            c.beginPath();
            c.arc(kose.sol ? r : 0, kose.ust ? r : 0, r, 0, 2 * Math.PI);
            c.fill();
        }
    }
}
