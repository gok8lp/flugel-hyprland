pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property color colPrimary: "#a8c7fa"
    readonly property color colOnPrimary: "#062e6f"
    readonly property color colSecondary: "#bec6dc"
    readonly property color colTertiary: "#ddbce0"
    readonly property color colLayer1: "#1f2024"
    readonly property color colLayer2: "#2a2b30"
    readonly property color colOnLayer1: "#e3e2e6"
    readonly property color colOutlineVariant: "#44474f"
    readonly property color colHover: "#33ffffff"
    readonly property real windowRounding: 12

    function transparentize(c, alpha) {
        return Qt.rgba(c.r, c.g, c.b, 1.0 - alpha);
    }

    function mix(c1, c2, ratio) {
        return Qt.rgba(
            c1.r * ratio + c2.r * (1 - ratio),
            c1.g * ratio + c2.g * (1 - ratio),
            c1.b * ratio + c2.b * (1 - ratio),
            c1.a * ratio + c2.a * (1 - ratio)
        );
    }
}
