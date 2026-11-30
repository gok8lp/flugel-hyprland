// Caelestia modules/dashboard/Dash.qml ızgarası: hava | profil | medya ; saat | takvim | kaynaklar.
import QtQuick
import QtQuick.Layouts

GridLayout {
    id: g
    property var renk
    property var sistem
    property var ayar
    property var oyn
    property var hava
    rowSpacing: 12
    columnSpacing: 12

    component Kart: Rectangle { color: g.renk.kap }

    Kart {
        Layout.column: 2; Layout.columnSpan: 3
        Layout.preferredWidth: 340
        Layout.fillHeight: true
        radius: 28
        ProfilKart { renk: g.renk; sistem: g.sistem; ayar: g.ayar }
    }
    Kart {
        Layout.row: 0; Layout.columnSpan: 2
        Layout.preferredWidth: 275
        Layout.preferredHeight: hk.implicitHeight
        radius: 42
        HavaKart { id: hk; renk: g.renk; hava: g.hava }
    }
    Kart {
        Layout.row: 1
        Layout.preferredWidth: saat.implicitWidth
        Layout.fillHeight: true
        radius: 16
        SaatKart { id: saat; renk: g.renk }
    }
    Kart {
        Layout.row: 1; Layout.column: 1; Layout.columnSpan: 3
        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(220, g.height - hk.implicitHeight - g.rowSpacing)
        radius: 28
        TakvimKart { renk: g.renk }
    }
    Kart {
        Layout.row: 1; Layout.column: 4
        Layout.preferredWidth: kaynak.implicitWidth
        Layout.fillHeight: true
        radius: 16
        KaynakKart { id: kaynak; renk: g.renk; sistem: g.sistem }
    }
    Kart {
        Layout.row: 0; Layout.column: 5; Layout.rowSpan: 2
        Layout.preferredWidth: 200
        Layout.fillHeight: true
        radius: 56
        MedyaKart { renk: g.renk; oyn: g.oyn }
    }
}
