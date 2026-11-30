// Caelestia dashboard kabuğu: üstte sekmeler (Dashboard / Media / Performance / Weather), altında kayan sayfalar.
import QtQuick
import Quickshell
import QtQuick.Layouts

Item {
    id: d
    property var renk
    property var sistem
    property var ayar
    property var oyn
    property var hava
    property int sekme: 0
    readonly property var sekmeler: [
        { ic: "dashboard", ad: "Dashboard" },
        { ic: "queue_music", ad: "Medya" },
        { ic: "speed", ad: "Performans" },
        { ic: "cloud", ad: "Hava" }
    ]

    // Sekme çubuğu
    Item {
        id: cubuk
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 16
        anchors.topMargin: 12
        height: 56
        MouseArea {
            anchors.fill: parent
            onWheel: w => d.sekme = Math.max(0, Math.min(3, d.sekme + (w.angleDelta.y < 0 ? 1 : -1)))
        }
        Row {
            id: sekmeSatir
            anchors.fill: parent
            anchors.topMargin: 4
            anchors.bottomMargin: 8
            Repeater {
                model: d.sekmeler
                delegate: Item {
                    id: tb
                    required property var modelData
                    required property int index
                    readonly property bool secili: d.sekme === index
                    width: sekmeSatir.width / 4; height: sekmeSatir.height
                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.max(ik.width, et.width) + 24; height: parent.height + 4
                        radius: 12
                        color: tm.containsMouse ? Qt.alpha(tb.secili ? d.renk.birincil : d.renk.yaziRengi, 0.1) : "transparent"
                    }
                    Simge {
                        id: ik
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: et.top
                        text: tb.modelData.ic; boyut: 22; dolgu: tb.secili ? 1 : 0
                        color: tb.secili ? d.renk.birincil : d.renk.yaziVar
                    }
                    Text {
                        id: et
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        text: tb.modelData.ad; font.pixelSize: 12
                        color: tb.secili ? d.renk.birincil : d.renk.yaziVar
                    }
                    MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: d.sekme = tb.index }
                }
            }
        }
        // Gösterge
        Rectangle {
            readonly property real w4: sekmeSatir.width / 4
            y: parent.height - 3
            height: 3; radius: 2
            width: 56
            x: w4 * d.sekme + (w4 - width) / 2
            color: d.renk.birincil
            Behavior on x { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
        }
        Rectangle { anchors.bottom: parent.bottom; anchors.bottomMargin: -4; width: parent.width; height: 1; color: d.renk.cizgiVar }
    }

    // Sayfalar
    Item {
        id: alan
        anchors.top: cubuk.bottom
        anchors.topMargin: 6
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        anchors.margins: 16
        clip: true

        Repeater {
            model: 4
            delegate: Item {
                id: sf
                required property int index
                width: alan.width; height: alan.height
                x: (index - d.sekme) * (alan.width + 16)
                visible: Math.abs(index - d.sekme) <= 1
                Behavior on x { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                Loader {
                    anchors.fill: parent
                    sourceComponent: [dash, medya, perf, havaSf][sf.index]
                }
            }
        }
    }

    Component {
        id: dash
        Item {
            DashSayfa { anchors.fill: parent; renk: d.renk; sistem: d.sistem; ayar: d.ayar; oyn: d.oyn; hava: d.hava }
        }
    }

    Component {
        id: medya
        Rectangle {
            radius: 28; color: d.renk.kap
            Column {
                anchors.centerIn: parent
                visible: !d.oyn.var_
                spacing: 12
                Simge { anchors.horizontalCenter: parent.horizontalCenter; text: "music_off"; boyut: 96; color: d.renk.yaziVar; opacity: 0.4 }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Medya yok"; color: d.renk.yaziVar; font.pixelSize: 20; opacity: 0.7 }
            }
            YuvarlakResim {
                visible: d.oyn.var_
                id: kp
                anchors.left: parent.left; anchors.leftMargin: 32
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(parent.height - 64, 280); height: width
                kaynak: d.oyn.kapak
                Rectangle { anchors.fill: parent; radius: width / 2; color: d.renk.kapYuksek; visible: !parent.hazir
                    Simge { anchors.centerIn: parent; text: "music_note"; boyut: 72; color: d.renk.yaziVar } }
            }
            Column {
                visible: d.oyn.var_
                anchors.left: kp.right; anchors.leftMargin: 36
                anchors.right: parent.right; anchors.rightMargin: 32
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Text { width: parent.width; elide: Text.ElideRight; text: d.oyn.baslik; color: d.renk.birincil; font.pixelSize: 24; font.weight: Font.DemiBold }
                Text { visible: text !== ""; width: parent.width; elide: Text.ElideRight; text: d.oyn.sanatci; color: d.renk.ikincil; font.pixelSize: 16 }
                Text { visible: text !== ""; width: parent.width; elide: Text.ElideRight; text: d.oyn.album; color: d.renk.cizgi; font.pixelSize: 13 }
                Item { width: 1; height: 8 }
                Rectangle {
                    width: parent.width; height: 8; radius: 4; color: d.renk.kapYuksek
                    Rectangle { width: parent.width * d.oyn.ilerleme; height: parent.height; radius: 4; color: d.renk.birincil }
                }
                Item { width: 1; height: 6 }
                Row {
                    spacing: 12
                    Repeater {
                        model: ["skip_previous", "pp", "skip_next"]
                        delegate: Rectangle {
                            id: bt
                            required property string modelData
                            readonly property bool orta: modelData === "pp"
                            width: orta ? 64 : 48; height: 48; radius: dm2.pressed ? 10 : 24
                            Behavior on radius { NumberAnimation { duration: 120 } }
                            color: orta ? d.renk.birincil : d.renk.kapYuksek
                            Simge { anchors.centerIn: parent; boyut: 26; dolgu: 1
                                text: bt.orta ? (d.oyn.caliyor ? "pause" : "play_arrow") : bt.modelData
                                color: bt.orta ? d.renk.uBirincil : d.renk.yaziRengi }
                            MouseArea { id: dm2; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: { const a = d.oyn.aktif; if (!a) return;
                                    Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/arka-uyut", "coz"]); if (bt.modelData === "skip_previous") a.previous(); else if (bt.modelData === "skip_next") a.next(); else a.togglePlaying(); } }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: perf
        RowLayout {
            spacing: 12
            Repeater {
                model: [
                    { ad: "İşlemci", ic: "memory", v: d.sistem.cpu, c: d.renk.birincil },
                    { ad: "Bellek", ic: "memory_alt", v: d.sistem.ram, c: d.renk.ucuncul },
                    { ad: "Disk (/)", ic: "hard_disk", v: d.sistem.disk, c: d.renk.ikincil }
                ]
                delegate: Rectangle {
                    id: pk
                    required property var modelData
                    Layout.fillWidth: true; Layout.fillHeight: true
                    radius: 28; color: d.renk.kap
                    Halka {
                        id: hl
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -14
                        width: Math.min(parent.width - 64, parent.height - 110); height: width
                        deger: pk.modelData.v; renk: pk.modelData.c; izRenk: d.renk.kapYuksek; kalinlik: 12
                        Column {
                            anchors.centerIn: parent
                            Simge { anchors.horizontalCenter: parent.horizontalCenter; text: pk.modelData.ic; boyut: 32; color: pk.modelData.c }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(pk.modelData.v * 100) + "%"; color: d.renk.yaziRengi; font.pixelSize: 24; font.weight: Font.DemiBold }
                        }
                    }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 20
                        text: pk.modelData.ad; color: d.renk.yaziVar; font.pixelSize: 15 }
                }
            }
        }
    }

    Component {
        id: havaSf
        Rectangle {
            id: hv
            radius: 28; color: d.renk.kap
            readonly property var hv_: d.hava
            readonly property bool tamam: hv_ && hv_.var_
            Column {
                visible: !hv.tamam
                anchors.centerIn: parent
                spacing: 10
                Simge { anchors.horizontalCenter: parent.horizontalCenter; text: "cloud_off"; boyut: 80; color: d.renk.yaziVar; opacity: 0.45 }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Hava verisi yükleniyor"; color: d.renk.yaziVar; font.pixelSize: 16; opacity: 0.7 }
            }
            Item {
                visible: hv.tamam
                anchors.fill: parent
                anchors.margins: 28
                Column {
                    id: sol
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.topMargin: 8
                    spacing: 4
                    Row {
                        spacing: 22
                        Simge { anchors.verticalCenter: parent.verticalCenter; text: hv.tamam ? hv.hv_.simge : "cloud"; boyut: 112; dolgu: 1; color: d.renk.ikincil }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            Text { text: hv.tamam ? Math.round(hv.hv_.temp) + "°C" : ""; color: d.renk.birincil; font.pixelSize: 56; font.weight: Font.DemiBold }
                            Text { text: hv.tamam ? hv.hv_.durum : ""; color: d.renk.yaziRengi; font.pixelSize: 18 }
                            Text { text: hv.tamam ? hv.hv_.sehir : ""; color: d.renk.yaziVar; font.pixelSize: 13 }
                        }
                    }
                }
                Grid {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.topMargin: 12
                    columns: 2; rowSpacing: 14; columnSpacing: 36
                    Repeater {
                        model: hv.tamam ? [
                            { ic: "thermostat", t: "Hissedilen", v: Math.round(hv.hv_.hissedilen) + "°C" },
                            { ic: "humidity_percentage", t: "Nem", v: hv.hv_.nem + "%" },
                            { ic: "air", t: "Rüzgar", v: Math.round(hv.hv_.ruzgar) + " km/sa" },
                            { ic: "speed", t: "Basınç", v: Math.round(hv.hv_.basinc) + " hPa" },
                            { ic: "wb_twilight", t: "Gün doğumu", v: hv.hv_.dogus },
                            { ic: "bedtime", t: "Gün batımı", v: hv.hv_.batis }
                        ] : []
                        delegate: Row {
                            required property var modelData
                            spacing: 10
                            Simge { anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.ic; boyut: 24; color: d.renk.birincil }
                            Column {
                                Text { text: parent.parent.modelData.t; color: d.renk.yaziVar; font.pixelSize: 12 }
                                Text { text: parent.parent.modelData.v; color: d.renk.yaziRengi; font.pixelSize: 16; font.weight: Font.DemiBold }
                            }
                        }
                    }
                }
                Row {
                    anchors.left: parent.left; anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    spacing: 10
                    Repeater {
                        model: hv.tamam ? hv.hv_.gunler : []
                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            width: (parent.width - 50) / 6; height: 128
                            radius: 20; color: d.renk.kapYuksek
                            Column {
                                anchors.centerIn: parent
                                spacing: 6
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: parent.parent.index === 0 ? "Bugün" : Qt.locale("tr_TR").dayName(new Date(parent.parent.modelData.t + "T12:00").getDay(), Locale.ShortFormat)
                                    color: d.renk.yaziVar; font.pixelSize: 12
                                }
                                Simge { anchors.horizontalCenter: parent.horizontalCenter; text: hv.hv_.simgeKod(parent.parent.modelData.k, true); boyut: 34; dolgu: 1; color: d.renk.ikincil }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Math.round(parent.parent.modelData.mx) + "° / " + Math.round(parent.parent.modelData.mn) + "°"
                                    color: d.renk.yaziRengi; font.pixelSize: 13
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
