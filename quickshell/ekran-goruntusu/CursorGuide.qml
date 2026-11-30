import QtQuick

Item {
    id: root
    required property int action
    required property int selectionMode
    required property string simgeFontFamily

    property string description: root.selectionMode === 2 ? "Bu ekranı seçmek için tıkla" : actionDescription

    property string actionDescription: switch (root.action) {
    case 0: return "Alanı kopyala (Sol tık) veya düzenle (Sağ tık)";
    case 1: return "Alanı düzenle";
    case 2: return "Google Lens ile ara";
    case 3: return "Metni tanı (OCR)";
    case 4: return "QR kodu tara";
    default: return "Bölgeyi kaydet";
    }

    property string materialSymbol: switch (root.action) {
    case 0:
    case 1: return "content_cut";
    case 2: return "image_search";
    case 3: return "document_scanner";
    case 4: return "qr_code_scanner";
    default: return "videocam";
    }

    property bool showDescription: true
    Timer {
        id: descTimeout
        interval: 1200
        running: true
        onTriggered: root.showDescription = false
    }
    onActionChanged: {
        root.showDescription = true;
        descTimeout.restart();
    }

    property int margins: 8
    implicitWidth: content.implicitWidth + margins * 2
    implicitHeight: content.implicitHeight + margins * 2

    Rectangle {
        id: content
        anchors.centerIn: parent
        property real padding: 10
        implicitHeight: 38
        implicitWidth: root.showDescription ? contentRow.implicitWidth + padding * 2 : implicitHeight
        clip: true

        topLeftRadius: 6
        bottomLeftRadius: implicitHeight - topLeftRadius
        bottomRightRadius: bottomLeftRadius
        topRightRadius: bottomLeftRadius

        color: Tema.colPrimary

        Behavior on implicitWidth { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        Row {
            id: contentRow
            anchors {
                verticalCenter: parent.verticalCenter
                left: parent.left
                leftMargin: content.padding
            }
            spacing: 10

            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: root.simgeFontFamily
                font.pixelSize: 20
                color: Tema.colOnPrimary
                text: root.materialSymbol
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showDescription
                opacity: root.showDescription ? 1 : 0
                color: Tema.colOnPrimary
                font.pixelSize: 13
                font.weight: Font.Medium
                text: root.description
                Behavior on opacity { NumberAnimation { duration: 140 } }
            }
        }
    }
}
