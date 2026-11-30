// Mpris: çalan (yoksa ilk) oynatıcıyı seçer; ilerlemeyi yoklar.
import QtQuick
import Quickshell.Services.Mpris

Item {
    id: o
    property bool etkin: false
    readonly property var aktif: {
        const l = Mpris.players.values;
        for (let i = 0; i < l.length; i++) if (l[i].isPlaying) return l[i];
        return l.length > 0 ? l[0] : null;
    }
    readonly property bool caliyor: aktif ? aktif.isPlaying : false
    readonly property bool var_: aktif !== null
    readonly property string baslik: aktif && aktif.trackTitle ? aktif.trackTitle : (aktif ? (aktif.identity || "Bilinmeyen parça") : "Medya yok")
    readonly property string sanatci: aktif && aktif.trackArtist ? aktif.trackArtist : ""
    readonly property string album: aktif && aktif.trackAlbum ? aktif.trackAlbum : ""
    readonly property string kapak: aktif && aktif.trackArtUrl ? aktif.trackArtUrl : ""
    property real ilerleme: 0
    function guncelle() {
        if (aktif && aktif.lengthSupported && aktif.length > 0)
            ilerleme = Math.max(0, Math.min(1, (aktif.position % aktif.length) / aktif.length));
        else ilerleme = 0;
    }
    Timer {
        running: o.etkin && o.caliyor
        interval: 1000; repeat: true; triggeredOnStart: true
        onTriggered: { if (o.aktif) o.aktif.positionChanged(); o.guncelle(); }
    }
    onAktifChanged: guncelle()
}
