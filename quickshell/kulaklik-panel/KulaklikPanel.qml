// Sol-alt köşeden kayarak çıkan kulaklık paneli (headset-surround-linux profilleri).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    Variants {
        model: Quickshell.screens.length > 0 ? [Quickshell.screens[0]] : []
        delegate: Component {
            PanelWindow {
                id: pencere
                required property var modelData
                screen: modelData

                readonly property int pw: 300
                readonly property int ph: Math.min(440, icerik.implicitHeight)
                readonly property int tetikAlt: 300   // alt şerit uzunluğu
                readonly property int tetikSol: 200   // sol şerit yüksekliği
                readonly property int tetikKalinlik: 3
                property bool acik: false
                property bool ipcTutuyor: false

                // Durum (durum.sh)
                property string varsayilan: ""
                property string cihazAd: ""
                property var mevcut: []          // kurulu profil sink adları
                property string sonProfil: "headset_surround"
                readonly property bool surroundAcik: varsayilan.indexOf("headset_") === 0

                anchors.bottom: true
                anchors.left: true
                implicitWidth: pw
                implicitHeight: ph
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "kulaklik-panel"

                mask: Region {
                    item: altSerit
                    Region { item: solSerit }
                }

                Renkler { id: renk }
                FontLoader { id: simgeFont; source: "MaterialSymbolsRounded.ttf" }

                Timer {
                    id: kapatZ
                    interval: 300
                    onTriggered: if (!altHover.hovered && !solHover.hovered && !panelHover.hovered && !pencere.ipcTutuyor) pencere.acik = false
                }
                function hoverDegisti(h) {
                    if (h) { kapatZ.stop(); pencere.acik = true; }
                    else kapatZ.restart();
                }

                // ---- Durumu oku ----
                Process {
                    id: durumSurec
                    command: [Quickshell.env("HOME") + "/.config/quickshell/kulaklik-panel/durum.sh"]
                    stdout: StdioCollector {
                        onStreamFinished: {
                            let v = "", ad = "", m = [];
                            for (const s of text.split("\n")) {
                                if (s.startsWith("default=")) v = s.slice(8);
                                else if (s.startsWith("desc=")) ad = s.slice(5);
                                else if (s.startsWith("var=")) m.push(s.slice(4));
                            }
                            pencere.varsayilan = v;
                            pencere.cihazAd = ad;
                            pencere.mevcut = m;
                            if (v.indexOf("headset_") === 0) pencere.sonProfil = v;
                        }
                    }
                }
                function yenile() { if (!durumSurec.running) durumSurec.running = true; }
                Component.onCompleted: yenile()
                onAcikChanged: if (acik) yenile()
                Timer { interval: 2000; repeat: true; running: pencere.acik; onTriggered: pencere.yenile() }

                // ---- Profil uygula ----
                Process { id: calistir }
                function uygula(hedef) {
                    calistir.command = [Quickshell.env("HOME") + "/.config/quickshell/kulaklik-panel/uygula.sh", hedef];
                    calistir.running = false;
                    calistir.running = true;
                    varsayilan = hedef === "stereo" ? "" : hedef;   // hemen görsel geri bildirim
                    yenileGec.restart();
                }
                Timer { id: yenileGec; interval: 600; onTriggered: pencere.yenile() }

                // ---- IPC: qs -c paneller ipc call kulaklik ac ----
                IpcHandler {
                    target: "kulaklik"
                    function ac(): void {
                        pencere.ipcTutuyor = true;
                        pencere.acik = true;
                        ipcZ.restart();
                    }
                }
                Timer {
                    id: ipcZ
                    interval: 6000
                    onTriggered: { pencere.ipcTutuyor = false; kapatZ.restart(); }
                }

                // Tetik şeritleri
                Item {
                    id: altSerit
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    width: pencere.pw
                    height: pencere.acik ? pencere.ph : pencere.tetikKalinlik
                    HoverHandler { id: altHover; onHoveredChanged: pencere.hoverDegisti(hovered) }
                }
                Item {
                    id: solSerit
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    width: pencere.acik ? 0 : pencere.tetikKalinlik
                    height: pencere.acik ? 0 : pencere.tetikSol
                    HoverHandler { id: solHover; onHoveredChanged: pencere.hoverDegisti(hovered) }
                }

                Item {
                    id: panel
                    width: pencere.pw
                    height: pencere.ph
                    x: 0
                    y: pencere.acik ? 0 : pencere.ph
                    Behavior on y { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }

                    HoverHandler { id: panelHover; onHoveredChanged: pencere.hoverDegisti(hovered) }

                    Rectangle { anchors.fill: parent; radius: 24; color: renk.yuzey }
                    // Sol-alt köşe düz
                    Rectangle { anchors.left: parent.left; anchors.bottom: parent.bottom; width: 30; height: 30; color: renk.yuzey }
                    Rectangle { anchors.left: parent.left; anchors.top: parent.top; anchors.topMargin: 24; anchors.bottom: parent.bottom; width: 24; color: renk.yuzey }
                    Rectangle { anchors.right: parent.right; anchors.rightMargin: 24; anchors.left: parent.left; anchors.bottom: parent.bottom; height: 24; color: renk.yuzey }

                    KulaklikIcerik {
                        id: icerik
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        renk: renk
                        simgeFont: simgeFont.name
                        varsayilan: pencere.varsayilan
                        cihazAd: pencere.cihazAd
                        mevcut: pencere.mevcut
                        surroundAcik: pencere.surroundAcik
                        canli: pencere.acik || panel.y < pencere.ph
                        onSec: (hedef) => pencere.uygula(hedef)
                        onAnahtar: pencere.uygula(pencere.surroundAcik ? "stereo" : (pencere.mevcut.indexOf(pencere.sonProfil) >= 0 ? pencere.sonProfil : "headset_surround"))
                    }
                }
            }
        }
    }
}
