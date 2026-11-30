// Renk paleti: ~/.cache/dms/dms-colors.json dosyasından (o anki mod: açık/koyu) okunur ve değişince güncellenir.
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: r
    // Dosya okunamazsa kullanılacak varsayılanlar
    property color yuzey: "#100d11"
    property color birincil: "#dabce6"
    property color yaziRengi: "#eee2ee"
    property color iz: "#2a242c"   // kaydırıcı arka izi
    // Dashboard için ek Material 3 rolleri
    property color kap: "#1d191f"            // surface_container
    property color kapYuksek: "#272329"      // surface_container_high
    property color uBirincil: "#3d2c47"
    property color birincilKap: "#553f5f"
    property color uBirincilKap: "#f3d9ff"
    property color ikincil: "#cfc1d6"
    property color ikincilKap: "#4c4352"
    property color uIkincilKap: "#ebdcf2"
    property color ucuncul: "#f2b7bd"
    property color ucunculKap: "#653b40"
    property color uUcunculKap: "#ffd9dc"
    property color yaziVar: "#cfc3d0"        // on_surface_variant
    property color cizgi: "#988e99"          // outline
    property color cizgiVar: "#4c444d"       // outline_variant

    // Simge fontu uygulama genelinde bir kez yüklenir ("Material Symbols Rounded")
    FontLoader { source: "MaterialSymbolsRounded.ttf" }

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
            r.kap = k.surface_container || r.kap;
            r.kapYuksek = k.surface_container_high || r.kapYuksek;
            r.uBirincil = k.on_primary || r.uBirincil;
            r.birincilKap = k.primary_container || r.birincilKap;
            r.uBirincilKap = k.on_primary_container || r.uBirincilKap;
            r.ikincil = k.secondary || r.ikincil;
            r.ikincilKap = k.secondary_container || r.ikincilKap;
            r.uIkincilKap = k.on_secondary_container || r.uIkincilKap;
            r.ucuncul = k.tertiary || r.ucuncul;
            r.ucunculKap = k.tertiary_container || r.ucunculKap;
            r.uUcunculKap = k.on_tertiary_container || r.uUcunculKap;
            r.yaziVar = k.on_surface_variant || r.yaziVar;
            r.cizgi = k.outline || r.cizgi;
            r.cizgiVar = k.outline_variant || r.cizgiVar;
        } catch (e) {
            console.log("sag-panel: renk dosyası okunamadı: " + e);
        }
    }
}
