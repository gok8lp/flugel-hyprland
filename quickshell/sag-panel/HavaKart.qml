// Caelestia dash/SmallWeather.qml karşılığı: simge + sıcaklık + durum (Hava.qml verisiyle).
import QtQuick

Item {
    id: w
    property var renk
    property var hava
    anchors.centerIn: parent
    implicitWidth: ic.implicitWidth + bilgi.implicitWidth + 20
    implicitHeight: Math.max(ic.implicitHeight, bilgi.implicitHeight) + 64
    Simge {
        id: ic
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        text: w.hava && w.hava.var_ ? w.hava.simge : "cloud_off"; boyut: 64; dolgu: 1
        color: w.renk.ikincil
    }
    Column {
        id: bilgi
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: ic.right
        anchors.leftMargin: 18
        spacing: 2
        Text {
            text: w.hava && w.hava.var_ ? Math.round(w.hava.temp) + "°C" : "--°C"
            color: w.renk.birincil
            font.pixelSize: 30; font.weight: Font.DemiBold
        }
        Text {
            text: w.hava && w.hava.var_ ? w.hava.durum : "Hava yükleniyor"
            color: w.renk.yaziVar
            font.pixelSize: 13
        }
    }
}
