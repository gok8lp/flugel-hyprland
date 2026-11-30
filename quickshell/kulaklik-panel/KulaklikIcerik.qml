// Panel içeriği: başlık, profil listesi, Stereo seçeneği ve surround anahtarı.
import QtQuick

Item {
    id: k
    required property var renk
    property string simgeFont: ""
    property string varsayilan: ""
    property string cihazAd: ""
    property var mevcut: []
    property bool surroundAcik: false
    property bool canli: false
    signal sec(string hedef)
    signal anahtar()

    implicitHeight: kol.implicitHeight + 28

    readonly property var profiller: [
        { sink: "headset_surround", ad: "Surround 7.1", simge: "surround_sound" },
        { sink: "headset_cinema",   ad: "Sinema (Dolby benzeri)", simge: "theaters" },
        { sink: "headset_bass",     ad: "Bass Boost", simge: "graphic_eq" }
    ]

    Column {
        id: kol
        x: 16; y: 14
        width: parent.width - 32
        spacing: 4

        // Başlık
        Row {
            height: 44
            spacing: 12
            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: k.simgeFont; font.pixelSize: 28
                color: k.renk.birincil; text: "headphones"
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: kol.width - 40
                Text {
                    text: "Kulaklık"; color: k.renk.yaziRengi
                    font.pixelSize: 17; font.bold: true
                }
                Text {
                    width: parent.width; elide: Text.ElideRight
                    text: k.cihazAd !== "" ? k.cihazAd : "Çıkış aygıtı yok"
                    color: k.renk.yaziRengi; opacity: 0.6; font.pixelSize: 12
                }
            }
        }

        // Sahne
        Sahne {
            width: kol.width
            renk: k.renk
            simgeFont: k.simgeFont
            canli: k.canli
            surround: k.surroundAcik
            profil: k.varsayilan
        }

        Rectangle { width: kol.width; height: 1; color: k.renk.iz }

        // Profiller
        Repeater {
            model: k.profiller
            delegate: Satir {
                required property var modelData
                readonly property bool var_: k.mevcut.indexOf(modelData.sink) >= 0
                visible: var_
                width: kol.width
                simge: modelData.simge
                metin: modelData.ad
                etkin: k.varsayilan === modelData.sink
                onTikla: k.sec(modelData.sink)
            }
        }

        // Kapalı / Stereo
        Satir {
            width: kol.width
            simge: "volume_up"
            metin: "Kapalı (Stereo)"
            etkin: k.varsayilan.indexOf("headset_") !== 0
            onTikla: k.sec("stereo")
        }

        Rectangle { width: kol.width; height: 1; color: k.renk.iz }

        // Surround aç/kapat anahtarı
        Item {
            width: kol.width; height: 44
            opacity: k.mevcut.length > 0 ? 1 : 0.4
            Text {
                anchors.verticalCenter: parent.verticalCenter
                x: 8; text: "Surround"
                color: k.renk.yaziRengi; font.pixelSize: 14
            }
            Rectangle {
                id: ray
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right; anchors.rightMargin: 8
                width: 46; height: 26; radius: 13
                color: k.surroundAcik ? k.renk.birincil : k.renk.iz
                Behavior on color { ColorAnimation { duration: 150 } }
                Rectangle {
                    y: 3; width: 20; height: 20; radius: 10
                    x: k.surroundAcik ? parent.width - width - 3 : 3
                    color: k.surroundAcik ? k.renk.yuzey : k.renk.yaziRengi
                    Behavior on x { NumberAnimation { duration: 150 } }
                }
            }
            MouseArea {
                anchors.fill: parent
                enabled: k.mevcut.length > 0
                cursorShape: Qt.PointingHandCursor
                onClicked: k.anahtar()
            }
        }
    }

    component Satir: Item {
        id: s
        property string simge: ""
        property string metin: ""
        property bool etkin: false
        signal tikla()
        height: 44
        Rectangle {
            anchors.fill: parent; radius: 14
            color: s.etkin ? Qt.rgba(k.renk.birincil.r, k.renk.birincil.g, k.renk.birincil.b, 0.18)
                           : (ma.containsMouse ? Qt.rgba(k.renk.yaziRengi.r, k.renk.yaziRengi.g, k.renk.yaziRengi.b, 0.08) : "transparent")
            Behavior on color { ColorAnimation { duration: 120 } }
        }
        Text {
            id: ic
            anchors.verticalCenter: parent.verticalCenter
            x: 12
            font.family: k.simgeFont; font.pixelSize: 22
            color: s.etkin ? k.renk.birincil : k.renk.yaziRengi
            text: s.simge
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: ic.right; anchors.leftMargin: 12
            anchors.right: tik.left; anchors.rightMargin: 8
            elide: Text.ElideRight
            text: s.metin; font.pixelSize: 14; font.bold: s.etkin
            color: s.etkin ? k.renk.birincil : k.renk.yaziRengi
        }
        Text {
            id: tik
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right; anchors.rightMargin: 12
            font.family: k.simgeFont; font.pixelSize: 20
            color: k.renk.birincil; text: "check"; visible: s.etkin
        }
        MouseArea {
            id: ma
            anchors.fill: parent; hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: s.tikla()
        }
    }
}
