// Sağ-alt köşeden kayarak çıkan müzik paneli (MPRIS + LRCLIB senkron sözler).
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris

Scope {
    Variants {
        // Yalnızca ilk (birincil) ekranda göster
        model: Quickshell.screens.length > 0 ? [Quickshell.screens[0]] : []
        delegate: Component {
            PanelWindow {
                id: pencere
                required property var modelData
                screen: modelData

                readonly property int pw: 340
                readonly property int ph: 200
                readonly property int tetikAlt: 340   // alt şerit panel genişliği kadar
                readonly property int tetikSag: 200   // sağ şerit yüksekliği
                readonly property int tetikKalinlik: 3
                property bool acik: false

                anchors.bottom: true
                anchors.right: true
                implicitWidth: pw
                implicitHeight: ph
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "muzik-panel"

                // Kapalıyken yalnızca iki ince tetik şeridi, açıkken tüm panel girdi alır
                mask: Region {
                    item: altSerit
                    Region { item: sagSerit }
                }

                Renkler { id: renk }

                FontLoader { id: simgeFont; source: "MaterialSymbolsRounded.ttf" }

                // Fare ayrıldıktan kısa süre sonra kapat (titremeyi önler)
                Timer {
                    id: kapatZ
                    interval: 250
                    onTriggered: if (!altHover.hovered && !sagHover.hovered && !panelHover.hovered && !pencere.surukleniyor) pencere.acik = false
                }
                property bool surukleniyor: icerik.surukleniyor

                function hoverDegisti(h) {
                    if (h) { kapatZ.stop(); pencere.acik = true; }
                    else kapatZ.restart();
                }

                // Alt kenar şeridi (köşeden panel genişliği kadar sola); açıkken tüm pencereyi kaplar
                Item {
                    id: altSerit
                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    width: pencere.pw
                    height: pencere.acik ? pencere.ph : pencere.tetikKalinlik
                    HoverHandler { id: altHover; onHoveredChanged: pencere.hoverDegisti(hovered) }
                }
                // Sağ kenar şeridi; açıkken küçülür (alt şerit zaten her yeri kapsar)
                Item {
                    id: sagSerit
                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    width: pencere.acik ? 0 : pencere.tetikKalinlik
                    height: pencere.acik ? 0 : pencere.tetikSag
                    HoverHandler { id: sagHover; onHoveredChanged: pencere.hoverDegisti(hovered) }
                }

                // Panelin kendisi: sağ-alttan kayar; sağ-alt köşe düz, diğerleri yuvarlak
                Item {
                    id: panel
                    width: pencere.pw
                    height: pencere.ph
                    // Yalnızca alttan dikey kayar (çapraz değil)
                    x: 0
                    y: pencere.acik ? 0 : pencere.ph
                    Behavior on y { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }

                    // Fare panelin herhangi bir yerindeyken açık kalsın
                    HoverHandler {
                        id: panelHover
                        onHoveredChanged: pencere.hoverDegisti(hovered)
                    }

                    Rectangle { anchors.fill: parent; radius: 24; color: renk.yuzey }
                    // Köşe düzleştirme: sağ ve alt kenara dayalı dikdörtgenler
                    Rectangle { anchors.right: parent.right; anchors.bottom: parent.bottom; width: 30; height: 30; color: renk.yuzey }
                    Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.topMargin: 24; anchors.bottom: parent.bottom; width: 24; color: renk.yuzey }
                    Rectangle { anchors.left: parent.left; anchors.leftMargin: 24; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 24; color: renk.yuzey }

                    MuzikIcerik {
                        id: icerik
                        anchors.fill: parent
                        renk: renk
                        simgeFont: simgeFont.name
                        aktif: pencere.acik
                    }
                }
            }
        }
    }
}
