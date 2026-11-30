// Renk paleti: ~/.cache/dms/dms-colors.json dosyasından (o anki mod: açık/koyu) okunur ve değişince güncellenir.
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: r
    // Panel arka planı sabit near-black; dosya okunamazsa varsayılanlar kullanılır
    property color yuzey: "#0b090c"
    property color birincil: "#dabce6"
    property color yaziRengi: "#eee2ee"
    property color iz: "#2a242c"   // ilerleme çubuğu arka izi

    // tema-oto: duvar kâğıdının kenar rengi (çerçeve/üst çubukla aynı); varsa panel zemini bu olur
    property string cerceveZemin: ""
    onCerceveZeminChanged: if (cerceveZemin !== "") r.yuzey = cerceveZemin
    FileView {
        path: Quickshell.env("HOME") + "/.cache/tema-oto/cerceve.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: { try { r.cerceveZemin = JSON.parse(text()).zemin || ""; } catch (e) { r.cerceveZemin = ""; } }
    }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/dms/dms-colors.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: r.oku(text())
    }

    function oku(metin) {
        try {
            const j = JSON.parse(metin);
            const acik = j.mode === "light";
            const k = j.colors[acik ? "light" : "dark"];
            r.yuzey = r.cerceveZemin !== "" ? r.cerceveZemin : (acik ? (k.surface_dim || k.surface) : k.surface);
            r.birincil = k.primary;
            r.yaziRengi = k.on_surface;
            r.iz = k.surface_container_highest || k.surface_variant;
        } catch (e) {
            console.log("muzik-panel: renk dosyası okunamadı: " + e);
        }
    }
}
