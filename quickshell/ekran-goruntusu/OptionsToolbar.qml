import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    required property string simgeFontFamily
    property int action: 0
    property int selectionMode: 0
    property bool systemAudio: false
    property bool microphone: false
    signal dismiss()

    readonly property bool recording: action === 5 || action === 6

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 46
    radius: 23
    color: Tema.colLayer1
    border.width: 1
    border.color: Tema.colOutlineVariant

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4

        // Yakalama türü: Ekran görüntüsü / Kayıt
        Repeater {
            model: [
                { icon: "screenshot_region", label: "Ekran görüntüsü", rec: false },
                { icon: "videocam", label: "Kayıt", rec: true }
            ]
            delegate: Rectangle {
                required property var modelData
                readonly property bool active: root.recording === modelData.rec
                implicitWidth: capRow.implicitWidth + 18
                implicitHeight: 34
                radius: 17
                color: active ? Tema.colPrimary : (capH.hovered ? Tema.colHover : "transparent")
                Row {
                    id: capRow
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: root.simgeFontFamily
                        font.pixelSize: 18
                        text: modelData.icon
                        color: active ? Tema.colOnPrimary : Tema.colOnLayer1
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        text: modelData.label
                        color: active ? Tema.colOnPrimary : Tema.colOnLayer1
                    }
                }
                HoverHandler { id: capH }
                TapHandler {
                    onTapped: {
                        if (modelData.rec === root.recording) return;
                        root.action = modelData.rec ? 5 : 0;
                        if (modelData.rec && root.selectionMode === 2)
                            root.selectionMode = 0;
                    }
                }
            }
        }

        Rectangle { Layout.alignment: Qt.AlignVCenter; width: 1; height: 22; color: Tema.colOutlineVariant }

        // Seçim modu: Alan / Ekran / Serbest
        Repeater {
            model: root.recording ? [
                { icon: "activity_zone", label: "Alan", mode: 0 },
                { icon: "desktop_windows", label: "Ekran", mode: 2 }
            ] : [
                { icon: "activity_zone", label: "Alan", mode: 0 },
                { icon: "desktop_windows", label: "Ekran", mode: 2 },
                { icon: "gesture", label: "Serbest", mode: 1 }
            ]
            delegate: Rectangle {
                required property var modelData
                readonly property bool active: root.selectionMode === modelData.mode
                implicitWidth: modRow.implicitWidth + 16
                implicitHeight: 34
                radius: 17
                color: active ? Tema.colPrimary : (modH.hovered ? Tema.colHover : "transparent")
                Row {
                    id: modRow
                    anchors.centerIn: parent
                    spacing: 5
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: root.simgeFontFamily
                        font.pixelSize: 18
                        text: modelData.icon
                        color: active ? Tema.colOnPrimary : Tema.colOnLayer1
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        text: modelData.label
                        color: active ? Tema.colOnPrimary : Tema.colOnLayer1
                    }
                }
                HoverHandler { id: modH }
                TapHandler { onTapped: root.selectionMode = modelData.mode }
            }
        }

        Rectangle { Layout.alignment: Qt.AlignVCenter; width: 1; height: 22; color: Tema.colOutlineVariant }

        // Eylemler
        Repeater {
            model: root.recording ? [] : [
                { icon: "content_copy", act: 0 },
                { icon: "edit", act: 1 },
                { icon: "image_search", act: 2 },
                { icon: "document_scanner", act: 3 },
                { icon: "qr_code_scanner", act: 4 }
            ]
            delegate: Rectangle {
                required property var modelData
                readonly property bool active: root.action === modelData.act
                implicitWidth: 34; implicitHeight: 34; radius: 17
                color: active ? Tema.colPrimary : (actH.hovered ? Tema.colHover : "transparent")
                Text {
                    anchors.centerIn: parent
                    font.family: root.simgeFontFamily
                    font.pixelSize: 19
                    text: modelData.icon
                    color: active ? Tema.colOnPrimary : Tema.colOnLayer1
                }
                HoverHandler { id: actH }
                TapHandler { onTapped: root.action = modelData.act }
            }
        }

        // Kayıt ses seçenekleri
        Rectangle {
            visible: root.recording
            implicitWidth: 34; implicitHeight: 34; radius: 17
            color: root.systemAudio ? Tema.colPrimary : (saH.hovered ? Tema.colHover : "transparent")
            Text {
                anchors.centerIn: parent
                font.family: root.simgeFontFamily
                font.pixelSize: 19
                text: root.systemAudio ? "volume_up" : "volume_off"
                color: root.systemAudio ? Tema.colOnPrimary : Tema.colOnLayer1
            }
            HoverHandler { id: saH }
            TapHandler { onTapped: root.systemAudio = !root.systemAudio }
        }
    }
}
