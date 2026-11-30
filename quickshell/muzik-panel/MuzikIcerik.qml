// Panelin içeriği: kapak, başlık, söz satırları, ilerleme çubuğu ve düğmeler.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Item {
    id: k
    required property var renk
    property string simgeFont: ""
    property bool aktif: false
    readonly property bool surukleniyor: ilerleme.basili

    // Çalan oynatıcıyı seç, yoksa ilkini al
    readonly property var oyuncu: {
        const l = Mpris.players.values;
        for (let i = 0; i < l.length; i++) if (l[i].isPlaying) return l[i];
        // Çalan yoksa başlığı olan (duraklatılmış) ilk oynatıcıyı, o da yoksa ilkini al
        for (let i = 0; i < l.length; i++) if (l[i].trackTitle) return l[i];
        return l.length > 0 ? l[0] : null;
    }
    // Söz alanı: Spotify'da her zaman, diğerlerinde yalnız söz bulunduysa görünür
    readonly property bool sozGorunur: soz.uygun && (soz.satirlar.length > 0 || (oyuncu && soz.spotifyMi(oyuncu)))
    readonly property real sure: oyuncu ? Math.max(0, oyuncu.length) : 0
    property real konum: 0

    function zaman(s) {
        s = Math.max(0, Math.floor(s));
        const d = Math.floor(s / 60), sn = s % 60;
        return d + ":" + (sn < 10 ? "0" : "") + sn;
    }

    // Konumu açıkken yoklama (position sinyal vermez)
    Timer {
        interval: 500; repeat: true; triggeredOnStart: true
        running: k.aktif && k.oyuncu !== null
        onTriggered: {
            if (k.oyuncu.positionSupported) k.oyuncu.positionChanged();
            if (!ilerleme.basili) k.konum = k.oyuncu.position;
            soz.guncelle(k.konum);
        }
    }

    // ---- Sözler (LRCLIB) ----
    QtObject {
        id: soz
        property var satirlar: []   // [{t: saniye, s: metin}]
        property string simdi: ""
        property string sonraki: ""
        property string anahtar: ""

        function temizle(b) {
            return b.replace(/\s*[\(\[][^\)\]]*[\)\]]/g, "").replace(/\s*\|.*$/, "").trim();
        }
        // Sezgisel "müzik mi?" kapısı:
        //  - Spotify her zaman müziktir.
        //  - Tarayıcıda (YouTube vb.) yalnız müzik gibi görünüyorsa: music.youtube.com adresi,
        //    ya da sanatçı "- Topic" / "VEVO" ile bitiyorsa; ayrıca süre ~10 dk'dan kısa olmalı.
        //    (Son koşul: LRCLIB sonuç dönerse söz satırları dolar; dönmezse alan gösterilmez.)
        function spotifyMi(o) {
            const kim = ((o.desktopEntry || "") + " " + (o.identity || "") + " " + (o.dbusName || "")).toLowerCase();
            return kim.indexOf("spotify") >= 0;
        }
        function muzikMi(o) {
            if (!o) return false;
            if (spotifyMi(o)) return true;
            if (o.length > 600) return false;
            const url = String((o.metadata && o.metadata["xesam:url"]) || "").toLowerCase();
            if (url.indexOf("music.youtube.com") >= 0) return true;
            const sanatci = (o.trackArtist || "").trim();
            return sanatci !== "" && /(-\s*topic|vevo)\s*$/i.test(sanatci);
        }
        property bool uygun: false      // müzik gibi görünüyor mu (arama yapılır)
        function getir() {
            const o = k.oyuncu;
            if (!o || !o.trackTitle) { satirlar = []; simdi = ""; sonraki = ""; anahtar = ""; uygun = false; return; }
            uygun = muzikMi(o);
            const baslik = temizle(o.trackTitle);
            const sanatci = (o.trackArtist || "").trim().replace(/\s*-\s*Topic\s*$/i, "");
            const sure = Math.round(o.length);
            const a = sanatci + "|" + baslik + "|" + sure + "|" + uygun;
            if (a === anahtar) return;
            anahtar = a;
            satirlar = []; simdi = ""; sonraki = "";
            if (!uygun || !sanatci || !baslik) return;
            const x = new XMLHttpRequest();
            const url = "https://lrclib.net/api/get?artist_name=" + encodeURIComponent(sanatci)
                + "&track_name=" + encodeURIComponent(baslik)
                + (sure > 0 ? "&duration=" + sure : "");
            x.onreadystatechange = function () {
                if (x.readyState !== XMLHttpRequest.DONE) return;
                if (soz.anahtar !== a) return;   // parça bu arada değiştiyse yoksay
                if (x.status !== 200) return;
                try {
                    const j = JSON.parse(x.responseText);
                    if (j.syncedLyrics) soz.satirlar = soz.coz(j.syncedLyrics);
                } catch (e) { console.log("muzik-panel: söz ayrıştırılamadı: " + e); }
            };
            x.open("GET", url);
            x.send();
        }
        // LRC zaman damgalarını ayrıştır: [mm:ss.xx] metin
        function coz(metin) {
            const out = [];
            for (const ln of metin.split("\n")) {
                const m = ln.match(/^((?:\[\d+:\d+(?:\.\d+)?\])+)\s*(.*)$/);
                if (!m) continue;
                const re = /\[(\d+):(\d+(?:\.\d+)?)\]/g;
                let t;
                while ((t = re.exec(m[1])) !== null)
                    out.push({ t: parseInt(t[1]) * 60 + parseFloat(t[2]), s: m[2] });
            }
            out.sort((p, q) => p.t - q.t);
            return out;
        }
        function guncelle(pos) {
            const l = satirlar;
            if (l.length === 0) { simdi = ""; sonraki = ""; return; }
            let i = -1;
            for (let n = 0; n < l.length; n++) { if (l[n].t <= pos) i = n; else break; }
            simdi = i >= 0 ? l[i].s : "";
            sonraki = (i + 1 < l.length) ? l[i + 1].s : "";
        }
        onSatirlarChanged: guncelle(k.konum)
    }
    Connections {
        target: k.oyuncu
        ignoreUnknownSignals: true
        function onTrackTitleChanged() { soz.getir(); }
        function onTrackArtistChanged() { soz.getir(); }
        function onLengthChanged() { soz.getir(); }
        function onMetadataChanged() { soz.getir(); }
    }
    onOyuncuChanged: soz.getir()
    Component.onCompleted: soz.getir()

    // ---- Oynatıcı yok ----
    Column {
        anchors.centerIn: parent
        spacing: 10
        visible: k.oyuncu === null
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "music_off"; font.family: k.simgeFont; font.pixelSize: 44
            color: k.renk.birincil; renderType: Text.NativeRendering
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Müzik çalmıyor"; font.pixelSize: 16; color: k.renk.yaziRengi
        }
    }

    // ---- Oynatıcı var ----
    Item {
        anchors.fill: parent
        anchors.margins: 16
        visible: k.oyuncu !== null

        // Kapak (parça değişince yumuşak geçiş)
        Rectangle {
            id: kapakKutu
            width: 84; height: 84; radius: 14
            color: k.renk.iz
            clip: true
            property string kaynak: k.oyuncu ? k.oyuncu.trackArtUrl : ""
            property string eski: ""
            onKaynakChanged: { yeni.opacity = 0; eskiRes.source = eski; eski = kaynak; yeni.opacity = 1; }
            Image { id: eskiRes; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true }
            Image {
                id: yeni
                anchors.fill: parent
                source: kapakKutu.kaynak
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                Behavior on opacity { NumberAnimation { duration: 300 } }
            }
            Text {
                anchors.centerIn: parent
                visible: yeni.status !== Image.Ready
                text: "music_note"; font.family: k.simgeFont; font.pixelSize: 36
                color: k.renk.birincil; renderType: Text.NativeRendering
            }
        }

        // Başlık + sanatçı (söz alanı yoksa kapağa göre dikey ortalanır)
        Column {
            anchors.left: kapakKutu.right; anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.top: k.sozGorunur ? parent.top : undefined
            anchors.verticalCenter: k.sozGorunur ? undefined : kapakKutu.verticalCenter
            spacing: 2
            Baslik {
                width: parent.width
                text: k.oyuncu ? (k.oyuncu.trackTitle || "Bilinmeyen parça") : ""
                pixelSize: 15; bold: true
                color: k.renk.yaziRengi
            }
            Text {
                width: parent.width
                text: k.oyuncu ? k.oyuncu.trackArtist : ""
                font.pixelSize: 12
                color: k.renk.yaziRengi; opacity: 0.65; elide: Text.ElideRight
            }
        }

        // Söz satırları (yalnız müzikte ve söz varsa).
        // Etkin satır değişince yeni satır aşağıdan kayarak belirir, eskisi yukarı kayıp solar;
        // altta bir sonraki satır soluk/küçük görünür.
        Item {
            id: sozKutu
            visible: k.sozGorunur
            anchors.left: kapakKutu.right; anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.bottom: kapakKutu.bottom
            height: 18 + 1 + 15

            property int hangi: 0
            property string gosterilen: ""
            readonly property real adim: slot.height

            // İki Text sırayla gelen/giden rolü üstlenir; arka arkaya değişimde yeniden hedeflenir (takılma yok)
            function degis(m) {
                if (m === gosterilen) return;
                const eski = hangi === 0 ? s0 : s1;
                const yeni = hangi === 0 ? s1 : s0;
                gosterilen = m;
                hangi = 1 - hangi;
                yeni.anim = false;
                yeni.text = m; yeni.y = adim; yeni.opacity = 0;
                yeni.anim = true;
                yeni.y = 0; yeni.opacity = m === "" ? 0 : 1;
                eski.y = -adim; eski.opacity = 0;
            }
            Connections {
                target: soz
                function onSimdiChanged() { sozKutu.degis(soz.simdi); }
                function onSonrakiChanged() { sonrakiMetin.text = soz.sonraki; sonrakiAnim.restart(); }
            }
            Component.onCompleted: { degis(soz.simdi); sonrakiMetin.text = soz.sonraki; }

            Item {
                id: slot
                width: parent.width
                height: 18
                clip: true
                component Satir: Text {
                    property bool anim: true
                    width: parent.width
                    font.pixelSize: 13; font.bold: true
                    color: k.renk.birincil; elide: Text.ElideRight
                    opacity: 0
                    Behavior on y { enabled: anim; NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                    Behavior on opacity { enabled: anim; NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                }
                Satir { id: s0 }
                Satir { id: s1 }
            }
            Text {
                id: sonrakiMetin
                anchors.top: slot.bottom; anchors.topMargin: 1
                width: parent.width
                font.pixelSize: 11
                color: k.renk.yaziRengi; opacity: 0.4; elide: Text.ElideRight
                NumberAnimation on opacity { id: sonrakiAnim; running: false; from: 0; to: 0.4; duration: 260; easing.type: Easing.OutCubic }
            }
        }

        // İlerleme çubuğu
        Item {
            id: ilerleme
            readonly property bool basili: ma.pressed
            anchors.left: parent.left; anchors.right: parent.right
            y: 96; height: 20
            property real oran: k.sure > 0 ? Math.max(0, Math.min(1, k.konum / k.sure)) : 0

            Dalga {
                anchors.fill: parent
                oran: ilerleme.oran
                caliyor: k.oyuncu ? k.oyuncu.isPlaying : false
                surukleniyor: ilerleme.basili
                vurgu: k.renk.birincil
                iz: k.renk.iz
            }
            MouseArea {
                id: ma
                anchors.fill: parent
                enabled: k.oyuncu && k.oyuncu.canSeek && k.sure > 0
                function git(mx) {
                    k.konum = Math.max(0, Math.min(1, mx / width)) * k.sure;
                    soz.guncelle(k.konum);
                }
                onPressed: m => git(m.x)
                onPositionChanged: m => { if (pressed) git(m.x) }
                onReleased: { if (k.oyuncu && k.oyuncu.positionSupported) k.oyuncu.position = k.konum; }
            }
        }
        Text {
            x: 0; y: 116
            text: k.zaman(k.konum); font.pixelSize: 11
            color: k.renk.yaziRengi; opacity: 0.65
        }
        Text {
            anchors.right: parent.right; y: 116
            text: k.zaman(k.sure); font.pixelSize: 11
            color: k.renk.yaziRengi; opacity: 0.65
        }

        // Düğmeler
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            spacing: 14

            Dugme {
                simge: "shuffle"
                destekli: k.oyuncu && k.oyuncu.shuffleSupported
                etkin: k.oyuncu && k.oyuncu.shuffle
                onTiklandi: k.oyuncu.shuffle = !k.oyuncu.shuffle
            }
            Dugme {
                simge: "skip_previous"; buyuk: true
                destekli: k.oyuncu && k.oyuncu.canGoPrevious
                onTiklandi: { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/arka-uyut", "coz"]); k.oyuncu.previous() }
            }
            Dugme {
                simge: k.oyuncu && k.oyuncu.isPlaying ? "pause" : "play_arrow"
                buyuk: true; dolgu: true
                destekli: k.oyuncu && (k.oyuncu.canTogglePlaying || k.oyuncu.canPlay)
                onTiklandi: { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/arka-uyut", "coz"]); k.oyuncu.togglePlaying() }
            }
            Dugme {
                simge: "skip_next"; buyuk: true
                destekli: k.oyuncu && k.oyuncu.canGoNext
                onTiklandi: { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/arka-uyut", "coz"]); k.oyuncu.next() }
            }
            Dugme {
                simge: k.oyuncu && k.oyuncu.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
                destekli: k.oyuncu && k.oyuncu.loopSupported
                etkin: k.oyuncu && k.oyuncu.loopState !== MprisLoopState.None
                onTiklandi: {
                    const s = k.oyuncu.loopState;
                    k.oyuncu.loopState = s === MprisLoopState.None ? MprisLoopState.Playlist
                        : (s === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None);
                }
            }
        }
    }

    // Tek düğme bileşeni
    component Dugme: Item {
        id: d
        property string simge: ""
        property bool destekli: true
        property bool etkin: false
        property bool buyuk: false
        property bool dolgu: false
        signal tiklandi()
        width: dolgu ? 44 : 34; height: 44
        opacity: destekli ? 1 : 0.3
        Rectangle {
            anchors.centerIn: parent
            width: d.dolgu ? 44 : 34; height: width; radius: width / 2
            color: d.dolgu ? k.renk.birincil : (dma.containsMouse && d.destekli ? k.renk.iz : "transparent")
            scale: dma.pressed ? 0.9 : 1
            Behavior on scale { NumberAnimation { duration: 100 } }
        }
        Text {
            anchors.centerIn: parent
            text: d.simge; font.family: k.simgeFont
            font.pixelSize: d.buyuk ? 28 : 22
            color: d.dolgu ? k.renk.yuzey : (d.etkin ? k.renk.birincil : k.renk.yaziRengi)
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: dma
            anchors.fill: parent
            hoverEnabled: true
            enabled: d.destekli
            onClicked: d.tiklandi()
        }
    }
}
