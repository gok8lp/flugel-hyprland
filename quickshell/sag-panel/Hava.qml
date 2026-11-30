// Hava servisi: hava.py (yerel Dux/DMS soketi) çıktısını 15 dakikada bir yeniler.
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: h
    property bool etkin: false
    property bool var_: false
    property real temp: 0
    property real hissedilen: 0
    property int nem: 0
    property real ruzgar: 0
    property real basinc: 0
    property bool gunduz: true
    property int kod: 0
    property string sehir: ""
    property string dogus: "--"
    property string batis: "--"
    property var gunler: []
    property double sonYukleme: 0

    readonly property string durum: {
        const k = h.kod;
        if (k === 0) return "Açık";
        if (k <= 2) return "Parçalı bulutlu";
        if (k === 3) return "Kapalı";
        if (k === 45 || k === 48) return "Sisli";
        if (k >= 51 && k <= 57) return "Çisenti";
        if (k >= 61 && k <= 67) return "Yağmurlu";
        if (k >= 71 && k <= 77) return "Karlı";
        if (k >= 80 && k <= 82) return "Sağanak";
        if (k === 85 || k === 86) return "Kar sağanağı";
        if (k >= 95) return "Fırtına";
        return "Bilinmiyor";
    }
    function simgeKod(k, gun) {
        if (k === 0) return gun ? "clear_day" : "clear_night";
        if (k <= 2) return gun ? "partly_cloudy_day" : "partly_cloudy_night";
        if (k === 3) return "cloud";
        if (k === 45 || k === 48) return "foggy";
        if (k >= 51 && k <= 57) return "rainy_light";
        if (k >= 61 && k <= 67) return "rainy";
        if (k >= 71 && k <= 77) return "cloudy_snowing";
        if (k >= 80 && k <= 82) return "rainy";
        if (k === 85 || k === 86) return "snowing";
        if (k >= 95) return "thunderstorm";
        return "cloud";
    }
    readonly property string simge: simgeKod(kod, gunduz)

    Process {
        id: p
        command: ["python3", Quickshell.env("HOME") + "/.config/quickshell/sag-panel/hava.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text);
                    if (!d.ok) { console.log("sag-panel hava: " + d.hata); return; }
                    h.temp = d.temp; h.hissedilen = d.hissedilen; h.nem = d.nem; h.ruzgar = d.ruzgar;
                    h.basinc = d.basinc; h.gunduz = d.gunduz; h.kod = d.kod; h.sehir = d.sehir;
                    h.dogus = d.dogus; h.batis = d.batis; h.gunler = d.gunler;
                    h.var_ = true; h.sonYukleme = Date.now();
                } catch (e) { console.log("sag-panel hava ayrıştırma: " + e); }
            }
        }
    }
    function yenile() { if (!p.running) p.running = true; }
    Timer {
        interval: 900000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: h.yenile()
    }
    onEtkinChanged: if (etkin && (Date.now() - sonYukleme > 300000)) yenile()
}
