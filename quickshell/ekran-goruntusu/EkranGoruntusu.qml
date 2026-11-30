pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: kok
    readonly property string dizin: Quickshell.env("HOME") + "/.config/quickshell/ekran-goruntusu"
    property bool acik: false
    property int baslangicEylem: 0

    FontLoader {
        id: simgeFont
        source: "MaterialSymbolsRounded.ttf"
    }

    Variants {
        model: Quickshell.screens
        delegate: Loader {
            id: ekranYukleyici
            required property var modelData
            active: kok.acik

            sourceComponent: RegionSelection {
                screen: ekranYukleyici.modelData
                scriptDir: kok.dizin
                simgeFontFamily: simgeFont.name
                action: kok.baslangicEylem
                onDismiss: kok.acik = false
            }
        }
    }

    IpcHandler {
        target: "ekran"
        function sec(): void {
            kok.baslangicEylem = 0;
            kok.acik = true;
        }
        function kayit(): void {
            kok.baslangicEylem = 5;
            kok.acik = true;
        }
        function ocr(): void {
            kok.baslangicEylem = 3;
            kok.acik = true;
        }
        function kapat(): void {
            kok.acik = false;
        }
    }
}
