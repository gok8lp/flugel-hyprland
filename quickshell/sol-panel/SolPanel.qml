// Sol kenardan sağa kayarak çıkan siyah-beyaz yerleşim + hızlı erişim paneli.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: kok
    readonly property string dizin: Quickshell.env("HOME") + "/.config/quickshell/sol-panel"

    Variants {
        model: Quickshell.screens  // 2026-12-17: her monitörde
        delegate: Component {
            PanelWindow {
                id: pencere
                required property var modelData
                screen: modelData

                // 2026-12-17: iki monitörün birleştiği kenarda menü, fare ~350 ms durunca açılır
                // (monitör değiştirirken geçen fare tetiklemesin); dış kenarlarda hemen açılır.
                readonly property bool solIc: Quickshell.screens.some(s => s.name !== modelData.name && Math.abs(s.x + s.width - modelData.x) < 2)
                readonly property bool sagIc: Quickshell.screens.some(s => s.name !== modelData.name && Math.abs(modelData.x + modelData.width - s.x) < 2)
                Timer {
                    id: kenarZ
                    interval: 350
                    property var izlenen: null
                    onTriggered: if (izlenen && izlenen.hovered) pencere.hoverDegisti(true)
                }
                function kenarHover(h, ic, izlenen) {
                    if (!h) { kenarZ.stop(); pencere.hoverDegisti(false); return; }
                    if (pencere.acik || !ic) { pencere.hoverDegisti(true); return; }
                    kenarZ.izlenen = izlenen;
                    kenarZ.restart();
                }

                readonly property int pw: 92
                readonly property int tetikKalinlik: 3
                readonly property int tetikUzunluk: 400
                property bool acik: false
                property var duzenler: []
                property string etkin: ""
                property int sayi: 0

                anchors.left: true
                anchors.top: true
                anchors.bottom: true
                implicitWidth: pw
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "sol-panel"

                // Kapalıyken yalnız sol ortadaki ince şerit girdi alır
                // (sol-üst köşe tetiği kaldırıldı: üst çubuktaki güç düğmesini kapatıyordu)
                mask: Region { item: vurus }

                Renkler { id: renk }
                FontLoader { id: simgeFont; source: "MaterialSymbolsRounded.ttf" }

                Timer {
                    id: kapatZ
                    interval: 250
                    onTriggered: if (!serH.hovered && !panelH.hovered) pencere.acik = false
                }
                function hoverDegisti(h) {
                    if (h) { kapatZ.stop(); pencere.acik = true; }
                    else kapatZ.restart();
                }

                // ---- Yerleşim önerilerini betikten oku ----
                Process {
                    id: listeSurec
                    command: [kok.dizin + "/yerlesim.sh", "liste"]
                    stdout: StdioCollector {
                        onStreamFinished: {
                            try {
                                const d = JSON.parse(text);
                                pencere.duzenler = d.duzenler;
                                pencere.etkin = d.etkin;
                                pencere.sayi = d.n;
                            } catch (e) { console.log("sol-panel: liste okunamadı: " + e); }
                        }
                    }
                }
                Timer { id: yenileZ; interval: 150; onTriggered: if (!listeSurec.running) listeSurec.running = true; else yenileZ.restart() }
                function yenile() { yenileZ.restart(); }
                Component.onCompleted: yenile()
                onAcikChanged: if (acik) yenile()

                Connections {
                    target: Hyprland
                    function onRawEvent(e) {
                        switch (e.name) {
                        case "openwindow": case "closewindow": case "movewindow": case "movewindowv2":
                        case "workspace": case "workspacev2": case "activespecial": case "activespecialv2":
                        case "changefloatingmode": case "focusedmon": case "windowtitle":
                            pencere.yenile();
                            break;
                        case "configreloaded":
                            // Config yeniden yüklenince Hyprland özel layout'u sıfırlar; kayıtlı düzeni geri kur
                            geriZ.restart();
                        }
                    }
                }

                // ---- Komut çalıştırıcılar ----
                Process { id: calistir }
                function calis(args) {
                    calistir.command = args;
                    calistir.running = false;
                    calistir.running = true;
                }
                function uygula(ad) {
                    calis([kok.dizin + "/yerlesim.sh", ad]);
                    yenileGec.restart();
                }
                Process { id: geriSurec; command: [kok.dizin + "/yerlesim.sh", "geri"] }
                Timer {
                    id: geriZ
                    interval: 500
                    onTriggered: { geriSurec.running = false; geriSurec.running = true; pencere.yenile(); }
                }
                function dose() {
                    calis([kok.dizin + "/yerlesim.sh", "dose"]);
                    yenileGec.restart();
                }
                Timer { id: yenileGec; interval: 500; onTriggered: pencere.yenile() }

                // ---- Girdi alanları ----
                // Kapalıyken 3px şerit (dikeyde ortalı, 400px), açıkken panel kadar
                Item {
                    id: vurus
                    x: 0
                    width: pencere.acik ? pencere.pw : pencere.tetikKalinlik
                    height: pencere.acik ? panel.height : pencere.tetikUzunluk
                    anchors.verticalCenter: parent.verticalCenter
                    HoverHandler { id: serH; onHoveredChanged: pencere.kenarHover(hovered, pencere.solIc, serH) }
                }

                // ---- Panel ----
                Item {
                    id: panel
                    width: pencere.pw
                    height: Math.min(icerik.implicitHeight + 28, parent.height * 0.7)
                    anchors.verticalCenter: parent.verticalCenter
                    x: pencere.acik ? 0 : -pencere.pw
                    scale: pencere.acik ? 1.0 : 0.88
                    transformOrigin: Item.Left
                    clip: true
                    Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

                    HoverHandler { id: panelH; onHoveredChanged: pencere.hoverDegisti(hovered) }

                    // Sol kenara yapışık, sağ köşeler 24px yuvarlak: genişletilmiş yuvarlak dikdörtgen sol dışına taşar
                    Rectangle {
                        x: -30; y: 0
                        width: parent.width + 30; height: parent.height
                        radius: 24
                        color: renk.zemin
                        border.width: 1
                        border.color: renk.kenar
                    }

                    Column {
                        id: icerik
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: 14
                        width: 68
                        spacing: 8

                        // 1. Otomatik
                        Rectangle {
                            width: 68; height: 62; radius: 14
                            color: otoH.hovered ? renk.hover : "transparent"
                            opacity: pencere.duzenler.length > 0 ? 1 : 0.4
                            Column {
                                anchors.centerIn: parent
                                spacing: 2
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.family: simgeFont.name; font.pixelSize: 28
                                    text: "auto_awesome_mosaic"; color: renk.beyaz
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.pixelSize: 11; text: "Oto"; color: renk.pasif
                                }
                            }
                            HoverHandler { id: otoH }
                            TapHandler { enabled: pencere.duzenler.length > 0; onTapped: pencere.uygula("oto") }
                        }

                        // 2. Öneriler
                        Repeater {
                            model: pencere.duzenler
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool secili: modelData.id === pencere.etkin
                                width: 68; height: 52; radius: 10
                                color: secili ? renk.beyaz : (h.hovered ? renk.hover : "transparent")
                                Sema {
                                    anchors.centerIn: parent
                                    width: 56; height: 36
                                    rects: modelData.rects
                                    anaRenk: parent.secili ? renk.siyah : renk.beyaz
                                    digerRenk: parent.secili ? Qt.tint(renk.siyah, Qt.rgba(renk.beyaz.r, renk.beyaz.g, renk.beyaz.b, 0.45)) : renk.pasif
                                }
                                HoverHandler { id: h }
                                TapHandler { onTapped: pencere.uygula(modelData.id) }
                            }
                        }
                        Text {
                            visible: pencere.duzenler.length === 0
                            width: 68
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            font.pixelSize: 11; color: renk.pasif
                            text: "Pencere yok"
                        }

                        // 2b. Döşemeye dön: floating'leri kaldır, layout'u dwindle'a döndür
                        Rectangle {
                            width: 68; height: 46; radius: 12
                            color: doseH.hovered ? renk.hover : "transparent"
                            Column {
                                anchors.centerIn: parent
                                spacing: 0
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.family: simgeFont.name; font.pixelSize: 24
                                    text: "restart_alt"; color: renk.beyaz
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.pixelSize: 10; text: "Döşemeye dön"; color: renk.pasif
                                }
                            }
                            HoverHandler { id: doseH }
                            TapHandler { onTapped: pencere.dose() }
                        }

                        // 3. Ayırıcı
                        Rectangle { width: 56; height: 1; color: renk.kenar; anchors.horizontalCenter: parent.horizontalCenter }

                        // 4. Hızlı erişim
                        Repeater {
                            model: [
                                { simge: "terminal", arg: "terminal" },
                                { simge: "folder_open", arg: "dosya" },
                                { simge: "smart_toy", arg: "claude" }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                width: 68; height: 46; radius: 12
                                color: hq.hovered ? renk.hover : "transparent"
                                Text {
                                    anchors.centerIn: parent
                                    font.family: simgeFont.name; font.pixelSize: 28
                                    text: modelData.simge; color: renk.beyaz
                                }
                                HoverHandler { id: hq }
                                TapHandler { onTapped: { pencere.calis([kok.dizin + "/hizli.sh", modelData.arg]); pencere.acik = false; } }
                            }
                        }
                    }
                }
            }
        }
    }
}
