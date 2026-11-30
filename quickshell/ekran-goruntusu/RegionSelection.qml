pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root
    required property string scriptDir
    required property string simgeFontFamily

    visible: false
    color: "transparent"
    WlrLayershell.namespace: "quickshell:regionSelector"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Ignore
    anchors { left: true; right: true; top: true; bottom: true }

    // action: 0=Copy, 1=Edit, 2=Search, 3=OCR, 4=QR, 5=Record, 6=RecordWithSound
    // selectionMode: 0=RectCorners, 1=Circle, 2=ScreenTarget
    property int action: 0
    property int selectionMode: 0
    property int phase: 0 // 0=Select, 1=Post
    property bool systemAudio: false
    signal dismiss()

    property color overlayColor: Qt.rgba(0, 0, 0, 0.42)
    property color selectionBorderColor: Tema.mix("#ffffff", Tema.colSecondary, 0.5)
    property color windowBorderColor: Tema.colSecondary
    property color windowFillColor: Qt.rgba(windowBorderColor.r, windowBorderColor.g, windowBorderColor.b, 0.15)

    property string screenshotPath: `/tmp/ekran-secim-${screen.name}.png`
    property real monitorScale: screen.devicePixelRatio || 1
    property real monitorOffsetX: screen.x
    property real monitorOffsetY: screen.y

    property real dragStartX: 0
    property real dragStartY: 0
    property real draggingX: 0
    property real draggingY: 0
    property real dragDiffX: 0
    property real dragDiffY: 0
    property bool draggedAway: (dragDiffX !== 0 || dragDiffY !== 0)
    property bool dragging: false
    property list<point> points: []
    property int mouseButton: Qt.LeftButton

    property var windowRegions: []
    readonly property bool isCircleSelection: selectionMode === 1
    readonly property bool isScreenMode: selectionMode === 2
    readonly property bool isRecording: action === 5 || action === 6

    property real targetedRegionX: -1
    property real targetedRegionY: -1
    property real targetedRegionWidth: 0
    property real targetedRegionHeight: 0

    property real regionWidth: Math.abs(draggingX - dragStartX)
    property real regionHeight: Math.abs(draggingY - dragStartY)
    property real regionX: Math.min(dragStartX, draggingX)
    property real regionY: Math.min(dragStartY, draggingY)

    function targetedRegionValid() {
        return targetedRegionX >= 0 && targetedRegionY >= 0;
    }

    function setRegionToTargeted() {
        const padding = 2;
        regionX = targetedRegionX - padding;
        regionY = targetedRegionY - padding;
        regionWidth = targetedRegionWidth + padding * 2;
        regionHeight = targetedRegionHeight + padding * 2;
    }

    function selectFullScreen() {
        regionX = 0;
        regionY = 0;
        regionWidth = screen.width;
        regionHeight = screen.height;
    }

    function updateTargetedRegion(x, y) {
        if (isScreenMode || isCircleSelection) {
            targetedRegionX = -1; targetedRegionY = -1;
            targetedRegionWidth = 0; targetedRegionHeight = 0;
            return;
        }
        const hit = windowRegions.find(r => r.at[0] <= x && x <= r.at[0] + r.size[0] && r.at[1] <= y && y <= r.at[1] + r.size[1]);
        if (hit) {
            targetedRegionX = hit.at[0];
            targetedRegionY = hit.at[1];
            targetedRegionWidth = hit.size[0];
            targetedRegionHeight = hit.size[1];
        } else {
            targetedRegionX = -1; targetedRegionY = -1;
            targetedRegionWidth = 0; targetedRegionHeight = 0;
        }
    }

    function iptalEt() {
        Quickshell.execDetached(["rm", "-f", screenshotPath]);
        dismiss();
    }

    function snip() {
        if (regionWidth <= 0 || regionHeight <= 0) {
            iptalEt();
            return;
        }
        const rx = Math.max(0, Math.min(regionX, screen.width - regionWidth));
        const ry = Math.max(0, Math.min(regionY, screen.height - regionHeight));
        const rw = Math.max(1, Math.min(regionWidth, screen.width - rx));
        const rh = Math.max(1, Math.min(regionHeight, screen.height - ry));

        let mod = "copy";
        if (action === 0 && mouseButton === Qt.RightButton) mod = "edit";
        else if (action === 1) mod = "edit";
        else if (action === 2) mod = "search";
        else if (action === 3) mod = "ocr";
        else if (action === 4) mod = "qr";
        else if (action === 5 || action === 6) mod = systemAudio ? "record_sound" : "record";

        const sx = Math.round(rx * monitorScale);
        const sy = Math.round(ry * monitorScale);
        const sw = Math.round(rw * monitorScale);
        const sh = Math.round(rh * monitorScale);

        Quickshell.execDetached([
            scriptDir + "/ekran-islem.sh", "kirp",
            String(sx), String(sy), String(sw), String(sh),
            screenshotPath, mod
        ]);
        dismiss();
    }

    // Aktif çalışma alanındaki pencereleri ve monitör geometrisini oku
    Process {
        id: pencereOku
        running: true
        command: ["bash", "-c", "hyprctl -j monitors && echo '---SPLIT---' && hyprctl -j clients"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parts = text.split("---SPLIT---");
                    const mons = JSON.parse(parts[0]);
                    const clients = JSON.parse(parts[1]);
                    const mon = mons.find(m => m.name === root.screen.name) || mons[0];
                    if (!mon) return;
                    root.monitorScale = mon.scale || 1;
                    root.monitorOffsetX = mon.x || 0;
                    root.monitorOffsetY = mon.y || 0;
                    const specialName = mon.specialWorkspace?.name || "";
                    const activeWsId = specialName ? mon.specialWorkspace.id : mon.activeWorkspace.id;
                    const filtered = clients
                        .filter(c => c.mapped && !c.hidden && c.workspace.id === activeWsId)
                        .sort((a, b) => (a.floating === b.floating ? 0 : (a.floating ? -1 : 1)))
                        .map(c => ({
                            at: [c.at[0] - root.monitorOffsetX, c.at[1] - root.monitorOffsetY],
                            size: [c.size[0], c.size[1]],
                            class: c.class || "",
                            title: c.title || ""
                        }));
                    root.windowRegions = filtered;
                } catch (e) {}
            }
        }
    }

    // Ekranı anlık dondur
    property bool hazir: false
    Process {
        id: dondurProc
        running: true
        command: ["grim", "-o", root.screen.name, root.screenshotPath]
        onExited: (code) => {
            root.hazir = (code === 0);
            root.visible = true;
        }
    }

    mask: Region {
        item: root.phase === 0 ? mouseArea : null
        Region { item: controls }
    }

    Image {
        anchors.fill: parent
        source: root.hazir ? `file://${root.screenshotPath}` : ""
        cache: false
        asynchronous: false
        fillMode: Image.Stretch
        visible: root.phase === 0
        focus: root.visible
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Escape) {
                Qt.callLater(root.iptalEt);
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        cursorShape: Qt.CrossCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true

        onPressed: (mouse) => {
            root.mouseButton = mouse.button;
            if (root.isScreenMode) return;
            root.dragStartX = mouse.x;
            root.dragStartY = mouse.y;
            root.draggingX = mouse.x;
            root.draggingY = mouse.y;
            root.dragging = true;
        }

        onReleased: (mouse) => {
            if (root.isScreenMode) {
                root.selectFullScreen();
                root.snip();
                return;
            }
            if (root.draggingX === root.dragStartX && root.draggingY === root.dragStartY) {
                if (root.targetedRegionValid())
                    root.setRegionToTargeted();
            } else if (root.isCircleSelection) {
                const pad = 6;
                const pts = root.points.length > 0 ? root.points : [{ x: mouseArea.mouseX, y: mouseArea.mouseY }];
                const minX = Math.min(...pts.map(p => p.x));
                const maxX = Math.max(...pts.map(p => p.x));
                const minY = Math.min(...pts.map(p => p.y));
                const maxY = Math.max(...pts.map(p => p.y));
                root.regionX = minX - pad;
                root.regionY = minY - pad;
                root.regionWidth = maxX - minX + pad * 2;
                root.regionHeight = maxY - minY + pad * 2;
            }
            root.snip();
        }

        onPositionChanged: (mouse) => {
            root.updateTargetedRegion(mouse.x, mouse.y);
            if (!root.dragging) return;
            root.draggingX = mouse.x;
            root.draggingY = mouse.y;
            root.dragDiffX = mouse.x - root.dragStartX;
            root.dragDiffY = mouse.y - root.dragStartY;
            root.points.push(Qt.point(mouse.x, mouse.y));
        }

        Loader {
            z: 2
            anchors.fill: parent
            active: !root.isCircleSelection
            sourceComponent: RectCornersSelectionDetails {
                regionX: root.regionX
                regionY: root.regionY
                regionWidth: root.regionWidth
                regionHeight: root.regionHeight
                mouseX: mouseArea.mouseX
                mouseY: mouseArea.mouseY
                color: root.selectionBorderColor
                overlayColor: root.overlayColor
                showAimLines: !root.isScreenMode
                breathingBorderOnly: root.phase === 1
            }
        }

        Loader {
            z: 2
            anchors.fill: parent
            active: root.isCircleSelection
            sourceComponent: CircleSelectionDetails {
                color: root.selectionBorderColor
                overlayColor: root.overlayColor
                points: root.points
            }
        }

        CursorGuide {
            z: 9999
            visible: root.phase === 0
            x: root.dragging ? root.regionX + root.regionWidth : mouseArea.mouseX
            y: root.dragging ? root.regionY + root.regionHeight : mouseArea.mouseY
            action: root.action
            selectionMode: root.selectionMode
            simgeFontFamily: root.simgeFontFamily
        }

        Repeater {
            model: (!root.isCircleSelection && !root.isScreenMode && root.phase === 0) ? root.windowRegions : []
            delegate: TargetRegion {
                z: 2
                required property var modelData
                clientDimensions: modelData
                targeted: !root.draggedAway
                    && root.targetedRegionX === modelData.at[0]
                    && root.targetedRegionY === modelData.at[1]
                    && root.targetedRegionWidth === modelData.size[0]
                    && root.targetedRegionHeight === modelData.size[1]
                opacity: root.draggedAway ? 0 : 0.9
                borderColor: root.windowBorderColor
                fillColor: targeted ? root.windowFillColor : "transparent"
                text: modelData.class
            }
        }

        // Alt araç çubuğu (mouseArea dışında ki tıklamalar ekran görüntüsü almasın)
    }

    Row {
        id: controls
        z: 10
        visible: root.phase === 0
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: root.visible ? 12 : -height
        }
        opacity: root.visible ? 1 : 0
        spacing: 8

        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        OptionsToolbar {
            id: toolbar
            simgeFontFamily: root.simgeFontFamily
            action: root.action
            selectionMode: root.selectionMode
            systemAudio: root.systemAudio
            onActionChanged: root.action = action
            onSelectionModeChanged: root.selectionMode = selectionMode
            onSystemAudioChanged: root.systemAudio = systemAudio
            onDismiss: root.iptalEt()
        }

        Rectangle {
            visible: root.isScreenMode
            anchors.verticalCenter: parent.verticalCenter
            width: 46; height: 46; radius: 23
            color: capBtnH.hovered ? Tema.colPrimary : Tema.colLayer1
            border.width: 1; border.color: Tema.colOutlineVariant
            Text {
                anchors.centerIn: parent
                font.family: root.simgeFontFamily
                font.pixelSize: 22
                text: root.isRecording ? "fiber_manual_record" : "screenshot_monitor"
                color: capBtnH.hovered ? Tema.colOnPrimary : Tema.colOnLayer1
            }
            HoverHandler { id: capBtnH }
            TapHandler {
                onTapped: {
                    root.selectFullScreen();
                    root.snip();
                }
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 46; height: 46; radius: 23
            color: closeBtnH.hovered ? "#ffb4ab" : Tema.colLayer1
            border.width: 1; border.color: Tema.colOutlineVariant
            Text {
                anchors.centerIn: parent
                font.family: root.simgeFontFamily
                font.pixelSize: 22
                text: "close"
                color: closeBtnH.hovered ? "#690005" : Tema.colOnLayer1
            }
            HoverHandler { id: closeBtnH }
            TapHandler { onTapped: root.iptalEt() }
        }
    }
}
