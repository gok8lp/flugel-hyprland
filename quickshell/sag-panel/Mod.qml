// Tema modu (açık/koyu) — tema-oto'nun yazdığı ~/.cache/tema-oto/cerceve.json'dan; simge kalınlığı için.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: m
    property bool acik: false
    FileView {
        path: Quickshell.env("HOME") + "/.cache/tema-oto/cerceve.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: { try { m.acik = JSON.parse(text()).mod === "light"; } catch (e) { m.acik = false; } }
    }
}
