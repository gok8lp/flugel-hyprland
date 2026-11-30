// Kalıcı ayarlar: ayarlar.json (profil fotoğrafı yolu). Resim sag-panel/ altına kopyalanır.
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: a
    readonly property string dizin: Quickshell.env("HOME") + "/.config/quickshell/sag-panel"
    property string profil: ""        // kayıtlı yol (sag-panel/profil.*)
    property int surum: 0             // önbellek kırmak için
    // Kayıt yoksa ~/.face
    property bool faceVar: false
    readonly property string profilYolu: profil !== "" ? profil : (faceVar ? Quickshell.env("HOME") + "/.face" : "")
    readonly property string profilKaynak: profilYolu !== "" ? "file://" + profilYolu : ""
    Component.onCompleted: faceTest.running = true
    Process {
        id: faceTest
        command: ["test", "-f", Quickshell.env("HOME") + "/.face"]
        onExited: kod => a.faceVar = (kod === 0)
    }

    function yaz() {
        dosya.setText(JSON.stringify({ profil: a.profil }, null, 2));
    }

    FileView {
        id: dosya
        path: a.dizin + "/ayarlar.json"
        watchChanges: false
        printErrors: false
        onLoaded: {
            try { a.profil = JSON.parse(text()).profil || ""; } catch (e) { console.log("sag-panel: ayarlar okunamadı: " + e); }
        }
    }

    // Seçici → kopyala → kaydet
    Process {
        id: sec
        command: ["python3", "-I", a.dizin + "/dosya-sec.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                const yol = text.trim();
                if (yol !== "") a.kopyala(yol);
            }
        }
        onRunningChanged: a.seciciAcik = running
    }
    property bool seciciAcik: false
    function sec_() { if (!sec.running) sec.running = true; }

    property string bekleyenHedef: ""
    Process {
        id: kop
        onExited: (kod) => {
            if (kod === 0) { a.profil = a.bekleyenHedef; a.surum++; a.yaz(); }
            else console.log("sag-panel: profil kopyalanamadı");
        }
    }
    function kopyala(kaynak) {
        const m = kaynak.match(/\.([A-Za-z0-9]+)$/);
        const uz = m ? m[1].toLowerCase() : "png";
        bekleyenHedef = a.dizin + "/profil-" + Date.now() + "." + uz;
        kop.command = ["sh", "-c", "rm -f \"$1\"/profil.*; cp -f -- \"$2\" \"$3\"", "sh", a.dizin, kaynak, bekleyenHedef];
        kop.running = true;
    }
}
