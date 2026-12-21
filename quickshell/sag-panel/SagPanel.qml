// Sağ ekran kenarından kayarak çıkan panel: ses, karakter (güç menüsü), parlaklık.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: kokIpc
    // Tek IPC dinleyicisi; her monitördeki panel isteği sinyalden alır (2026-12-17)
    signal dashboardIstendi()
    signal panelIstendi()
    IpcHandler {
        target: "sagpanel"
        function dashboard(): void { kokIpc.dashboardIstendi(); }
        function panel(): void { kokIpc.panelIstendi(); }
    }
    Variants {
        // Yalnızca ilk (birincil) ekranda göster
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
                function hoverDegisti(h) {
                    if (h) { kapatZ.stop(); pencere.acik = true; }
                    else kapatZ.restart();
                }

                readonly property int panelGenislik: 112
                readonly property int panelYukseklik: 520
                // Dashboard açıkken panel dikeyde biraz uzar; ses/parlaklık kolonu 520'lik kalıp ortalanır
                property real kapsamYukseklik: (dashAcik || genis > 1) ? 590 : 520
                Behavior on kapsamYukseklik { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                readonly property int dashGenislik: 871
                property bool acik: false
                property bool dashAcik: false
                property bool suruyor: false
                // Dashboard'un açılan kısmının genişliği (0..dashGenislik); sürüklerken fareyi izler
                property real genis: 0
                Behavior on genis {
                    enabled: !pencere.suruyor
                    NumberAnimation { duration: 480; easing.type: Easing.OutBack; easing.overshoot: 0.7 }
                }
                onDashAcikChanged: if (!suruyor) genis = dashAcik ? dashGenislik : 0

                anchors.top: true
                anchors.bottom: true
                anchors.right: true
                implicitWidth: panelGenislik + dashGenislik + 40
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "sag-panel"
                WlrLayershell.keyboardFocus: pencere.dashAcik ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

                // Yalnızca tetik şeridi / panel girdi alır; geri kalan her yer geçirgen
                mask: Region { item: hit }

                Renkler { id: renk }
                Sistem { id: sistem; etkin: pencere.dashAcik || pencere.genis > 1 }
                Oynatici { id: oyn; etkin: pencere.dashAcik || pencere.genis > 1 }
                Ayarlar { id: ayar }
                Hava { id: hava; etkin: pencere.dashAcik || pencere.genis > 1 }
                readonly property var renkN: renk
                readonly property var sistemN: sistem
                readonly property var ayarN: ayar
                readonly property var oynN: oyn
                readonly property var havaN: hava

                // Ses / parlaklık durumu
                property real ses: 0
                property real parlaklik: 0
                property bool surukleniyor: sesK.basili || parK.basili

                Process {
                    id: sesOku
                    command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
                    stdout: StdioCollector {
                        onStreamFinished: {
                            const m = text.match(/([0-9.]+)/);
                            if (m && !sesK.basili) pencere.ses = Math.min(1, parseFloat(m[1]));
                        }
                    }
                }
                Process {
                    id: sesYaz
                    property real hedef: 0
                    command: ["wpctl", "set-volume", "-l", "1", "@DEFAULT_AUDIO_SINK@", hedef.toFixed(2)]
                }
                Process {
                    id: parOku
                    command: ["brightnessctl", "-m"]
                    stdout: StdioCollector {
                        onStreamFinished: {
                            const p = text.trim().split(",");
                            if (p.length >= 4 && !parK.basili) pencere.parlaklik = parseInt(p[3]) / 100;
                        }
                    }
                }
                Process {
                    id: parYaz
                    property int hedef: 0
                    command: ["brightnessctl", "set", hedef + "%"]
                }
                Process { id: guc; command: ["dms", "ipc", "call", "powermenu", "toggle"] }

                function yenile() {
                    if (!sesOku.running) sesOku.running = true;
                    if (!parOku.running) parOku.running = true;
                }

                // Açıkken hafif yoklama (1.5 sn)
                Timer {
                    interval: 1500; repeat: true
                    running: pencere.acik
                    onTriggered: pencere.yenile()
                }
                onAcikChanged: {
                    if (!acik) dashAcik = false;
                    if (acik) yenile();
                    durumYaz.command = ["sh", "-c", "printf %s " + (acik ? "1" : "0") + " > \"$XDG_RUNTIME_DIR/sag-panel-durum\""];
                    durumYaz.running = true;
                }

                // Dux'un kendi ses/parlaklık göstergesi panel açıkken çıkmasın diye durumu dosyaya yaz
                Process { id: durumYaz }

                // Fare ayrıldıktan kısa süre sonra kapat (titremeyi önler)
                Timer {
                    id: kapatZ
                    interval: pencere.dashAcik ? 700 : 450
                    onTriggered: if (!ipcZ.running && !hover.hovered && !panelHover.hovered && !pencere.surukleniyor && !pencere.suruyor && !ayar.seciciAcik) pencere.acik = false
                }

                // IPC ile açılınca fare üstünde olmasa da 6 sn açık kalır
                Timer {
                    id: ipcZ
                    interval: 6000
                    onTriggered: kapatZ.restart()
                }
                // Kısayol isteği (kokIpc) yalnız odaktaki monitörün panelinde işlenir
                Connections {
                    target: kokIpc
                    function onDashboardIstendi() {
                        if (!(Hyprland.focusedMonitor !== null && Hyprland.focusedMonitor.name === pencere.screen.name)) return;
                        if (pencere.acik && pencere.dashAcik) {
                            pencere.dashAcik = false;
                        } else {
                            pencere.acik = true;
                            pencere.dashAcik = true;
                            ipcZ.restart();
                        }
                    }
                    function onPanelIstendi() {
                        if (!(Hyprland.focusedMonitor !== null && Hyprland.focusedMonitor.name === pencere.screen.name)) return;
                        if (pencere.acik) { pencere.acik = false; }
                        else { pencere.acik = true; ipcZ.restart(); }
                    }
                }

                // Girdi alanı: kapalıyken 6px şerit (ekran yüksekliğinin %60'ı, ortalı), açıkken tüm panel
                Item {
                    id: hit
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    height: pencere.acik ? pencere.kapsamYukseklik : pencere.height * 0.6
                    width: pencere.acik ? pencere.panelGenislik + pencere.genis : 6

                    HoverHandler {
                        id: hover
                        onHoveredChanged: pencere.kenarHover(hovered, pencere.sagIc, hover)
                    }
                }

                // Panelin kendisi: sağdan kayar, yalnızca sol köşeler yuvarlak; dashboard açılınca sola doğru genişler
                Item {
                    id: panel
                    width: pencere.panelGenislik + pencere.genis
                    height: pencere.kapsamYukseklik
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: pencere.acik ? 0 : -pencere.panelGenislik
                    Behavior on anchors.rightMargin { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
                    focus: pencere.dashAcik
                    Keys.onEscapePressed: pencere.acik = false

                    // Fare panelin herhangi bir yerindeyken (çubuklar, karakter dahil) açık kalsın
                    HoverHandler {
                        id: panelHover
                        onHoveredChanged: {
                            if (hovered) kapatZ.stop();
                            else kapatZ.restart();
                        }
                    }

                    // Sağ köşeler düz olsun diye arkaya fazladan dikdörtgen koyuyoruz
                    Rectangle {
                        anchors.fill: parent
                        radius: 28
                        color: renk.yuzey
                    }
                    Rectangle {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: 30
                        color: renk.yuzey
                    }

                    // Çek-aç: panelin her boş noktasından sola sürükle = dashboard açılır (eşik 30px), geri sürükle = kapanır
                    DragHandler {
                        id: cek
                        target: null
                        yAxis.enabled: false
                        property real baz: 0
                        readonly property real dx: centroid.scenePosition.x - centroid.scenePressPosition.x
                        onActiveChanged: {
                            if (active) {
                                baz = pencere.dashAcik ? pencere.dashGenislik : 0;
                                pencere.suruyor = true;
                            } else {
                                const acilacak = pencere.dashAcik ? (baz - pencere.genis) <= 30 : pencere.genis > 30;
                                pencere.suruyor = false;
                                pencere.dashAcik = acilacak;
                                pencere.genis = acilacak ? pencere.dashGenislik : 0;
                            }
                        }
                        onDxChanged: if (active) pencere.genis = Math.max(0, Math.min(pencere.dashGenislik, baz - dx))
                    }

                    // Touchpad iki parmak yatay kaydırma / yatay teker: sola = aç, sağa = kapat
                    WheelHandler {
                        id: yatayTeker
                        orientation: Qt.Horizontal
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        blocking: false
                        property real birikim: 0
                        onWheel: event => {
                            if (kilit.running) return;
                            birikim += event.angleDelta.x;
                            if (birikim <= -90) { pencere.dashAcik = true; birikim = 0; kilit.restart(); }
                            else if (birikim >= 90) { pencere.dashAcik = false; birikim = 0; kilit.restart(); }
                        }
                    }
                    Timer { id: kilit; interval: 450; onTriggered: yatayTeker.birikim = 0 }

                    // Dashboard: panelin solunda, açılan genişlik kadar görünür
                    Item {
                        id: dashKap
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: pencere.genis
                        clip: true
                        opacity: Math.min(1, pencere.genis / (pencere.dashGenislik * 0.5))
                        Dashboard {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: pencere.dashGenislik
                            renk: pencere.renkN
                            sistem: pencere.sistemN
                            ayar: pencere.ayarN
                            oyn: pencere.oynN
                            hava: pencere.havaN
                        }
                    }

                    // Ses/parlaklık kolonu: panelin sağ ucunda sabit
                    Item {
                        id: kolon
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        height: pencere.panelYukseklik
                        width: pencere.panelGenislik

                    // Dashboard tutamacı (2026-11-13 yeniden tasarım): bekleyişte ince hap çizgi; üzerine gelince
                    // yumuşakça genişleyip içinde ok beliren hap olur. Tıklama alanı geniş. Açıkken ok ters döner.
                    Item {
                        id: tutamac
                        x: 0
                        y: (parent.height - height) / 2
                        width: 34; height: 96
                        readonly property bool aktif: tm.containsMouse || tm.pressed || pencere.dashAcik

                        Rectangle {
                            id: hap
                            anchors.centerIn: parent
                            width: tutamac.aktif ? 24 : 5
                            height: tutamac.aktif ? 60 : 44
                            radius: width / 2
                            color: tm.pressed ? renk.birincil
                                 : tutamac.aktif ? renk.birincilKap
                                 : renk.cizgi
                            opacity: tutamac.aktif ? 1 : 0.55
                            Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.4 } }
                            Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 160 } }
                            Behavior on opacity { NumberAnimation { duration: 160 } }

                            Simge {
                                anchors.centerIn: parent
                                text: "chevron_left"; boyut: 20
                                color: tm.pressed ? renk.uBirincil : renk.uBirincilKap
                                opacity: tutamac.aktif ? 1 : 0
                                scale: tutamac.aktif ? 1 : 0.6
                                rotation: pencere.dashAcik ? 180 : 0
                                Behavior on opacity { NumberAnimation { duration: 140 } }
                                Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                Behavior on rotation { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                            }
                        }

                        MouseArea {
                            id: tm
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: pencere.dashAcik = !pencere.dashAcik
                        }
                    }

                    // Ses kaydırıcısı (üst)
                    DikeyKaydirici {
                        id: sesK
                        x: 36; y: 16
                        width: 60; height: 190
                        simge: pencere.ses <= 0.001 ? "volume_off" : "volume_up"
                        deger: pencere.ses
                        doluRenk: renk.birincil; izRenk: renk.iz; yaziRengi: renk.yaziRengi
                        onDegisti: v => { pencere.ses = v; sesYaz.hedef = v; sesYaz.running = false; sesYaz.running = true }
                    }

                    // Karakter (orta)
                    Karakter {
                        x: 36; y: 215
                        width: 60; height: 90
                        govdeRengi: renk.birincil
                        koyu: renk.yuzey
                        etkin: pencere.acik
                        onTiklandi: guc.running = true
                    }

                    // Parlaklık kaydırıcısı (alt)
                    DikeyKaydirici {
                        id: parK
                        x: 36; y: 314
                        width: 60; height: 190
                        simge: "light_mode"
                        deger: pencere.parlaklik
                        doluRenk: renk.birincil; izRenk: renk.iz; yaziRengi: renk.yaziRengi
                        onDegisti: v => { pencere.parlaklik = v; parYaz.hedef = Math.max(1, Math.round(v * 100)); parYaz.running = false; parYaz.running = true }
                    }
                    }
                }
            }
        }
    }
}
