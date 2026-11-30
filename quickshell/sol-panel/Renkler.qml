// Dinamik palet: ~/.cache/dms/dms-colors.json (o anki mod: açık/koyu); duvar kâğıdı değişince güncellenir.
// Ad'lar eski siyah-beyaz paletle aynı kaldı: zemin = panel zemini, beyaz = ön plan, siyah = ön plan üstündeki yazı.
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: r
    property color zemin: "#000000"
    property color kenar: "#2a2a2a"
    property color beyaz: "#f2f2f2"
    property color pasif: "#8a8a8a"
    property color siyah: "#0a0a0a"
    property color hover: Qt.rgba(beyaz.r, beyaz.g, beyaz.b, 0.12)

    // tema-oto: duvar kâğıdının kenar rengi (çerçeve/üst çubukla aynı); varsa panel zemini bu olur
    property string cerceveZemin: ""
    onCerceveZeminChanged: if (cerceveZemin !== "") r.zemin = cerceveZemin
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
            r.zemin = r.cerceveZemin !== "" ? r.cerceveZemin : (acik ? (k.surface_dim || k.surface) : k.surface);
            r.kenar = k.outline_variant || r.kenar;
            r.beyaz = k.on_surface || r.beyaz;
            r.pasif = k.on_surface_variant || r.pasif;
            r.siyah = acik ? (k.surface_container_lowest || "#ffffff") : (k.surface_container_lowest || k.surface);
        } catch (e) {
            console.log("sol-panel: renk dosyası okunamadı: " + e);
        }
    }
}
