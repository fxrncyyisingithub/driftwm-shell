import QtQuick
import "../.."

Rectangle {
    id: mapRoot
    property bool closeOnAction: false

    radius: 22
    color: Theme.surfaceContainer
    border.width: 1
    border.color: Theme.outlineVariant
    clip: true

    property var bounds: {
        let minX = -2600, maxX = 4500, minY = -1800, maxY = 1800;
        for (let i = 0; i < ShellState.canvasWindows.length; i++) {
            const w = ShellState.canvasWindows[i];
            minX = Math.min(minX, w.x - 400);
            maxX = Math.max(maxX, w.x + w.w + 400);
            minY = Math.min(minY, w.y - 400);
            maxY = Math.max(maxY, w.y + w.h + 400);
        }
        for (let j = 0; j < ShellState.canvasOutputs.length; j++) {
            const o = ShellState.canvasOutputs[j];
            const vw = o.w / Math.max(0.05, o.zoom);
            const vh = o.h / Math.max(0.05, o.zoom);
            minX = Math.min(minX, o.camX - 300);
            maxX = Math.max(maxX, o.camX + vw + 300);
            minY = Math.min(minY, o.camY - 300);
            maxY = Math.max(maxY, o.camY + vh + 300);
        }
        return { minX: minX, maxX: maxX, minY: minY, maxY: maxY };
    }

    property real pad: 16
    property real availW: Math.max(10, width - pad * 2)
    property real availH: Math.max(10, height - pad * 2)
    property real spanX: Math.max(100, bounds.maxX - bounds.minX)
    property real spanY: Math.max(100, bounds.maxY - bounds.minY)
    property real scaleFactor: Math.min(availW / spanX, availH / spanY)
    property real offX: pad + (availW - spanX * scaleFactor) / 2
    property real offY: pad + (availH - spanY * scaleFactor) / 2

    function toMapX(wx) { return offX + (wx - bounds.minX) * scaleFactor; }
    function toMapY(wy) { return offY + (wy - bounds.minY) * scaleFactor; }
    function toWorldX(mx) { return bounds.minX + (mx - offX) / scaleFactor; }
    function toWorldY(my) { return bounds.minY + (my - offY) / scaleFactor; }

    readonly property var activeOut: {
        for (let i = 0; i < ShellState.canvasOutputs.length; i++) {
            if (ShellState.canvasOutputs[i] && ShellState.canvasOutputs[i].active) return ShellState.canvasOutputs[i];
        }
        return ShellState.canvasOutputs.length > 0 ? ShellState.canvasOutputs[0] : null;
    }

    // Indicatori direzionali per finestre fuori dal viewport attivo
    readonly property var offscreenIndicators: {
        const out = activeOut;
        if (!out || width < 40 || height < 40) return [];
        const vw = out.w / Math.max(0.05, out.zoom);
        const vh = out.h / Math.max(0.05, out.zoom);
        const vx1 = out.camX;
        const vy1 = out.camY;
        const vx2 = vx1 + vw;
        const vy2 = vy1 + vh;
        const vcx = vx1 + vw * 0.5;
        const vcy = vy1 + vh * 0.5;

        const mcx = toMapX(vcx);
        const mcy = toMapY(vcy);
        const margin = 18;
        const halfBoxW = Math.max(20, width * 0.5 - margin);
        const halfBoxH = Math.max(20, height * 0.5 - margin);

        const res = [];
        for (let i = 0; i < ShellState.canvasWindows.length; i++) {
            const w = ShellState.canvasWindows[i];
            if (!w || w.widget) continue;
            const wcx = w.x + w.w * 0.5;
            const wcy = w.y + w.h * 0.5;
            if (wcx >= vx1 && wcx <= vx2 && wcy >= vy1 && wcy <= vy2) continue;

            const dx = toMapX(wcx) - mcx;
            const dy = toMapY(wcy) - mcy;
            if (Math.abs(dx) < 1 && Math.abs(dy) < 1) continue;

            const tx = Math.abs(dx) > 0.001 ? halfBoxW / Math.abs(dx) : 1e9;
            const ty = Math.abs(dy) > 0.001 ? halfBoxH / Math.abs(dy) : 1e9;
            const t = Math.min(1.0, Math.min(tx, ty));
            const px = Math.max(margin, Math.min(width - margin, mcx + dx * t));
            const py = Math.max(margin, Math.min(height - margin, mcy + dy * t));

            const ang = Math.atan2(dy, dx) * 180.0 / Math.PI;
            let arrow = "\u2192";
            if (ang >= -22.5 && ang < 22.5) arrow = "\u2192";
            else if (ang >= 22.5 && ang < 67.5) arrow = "\u2198";
            else if (ang >= 67.5 && ang < 112.5) arrow = "\u2193";
            else if (ang >= 112.5 && ang < 157.5) arrow = "\u2199";
            else if (ang >= 157.5 || ang < -157.5) arrow = "\u2190";
            else if (ang >= -157.5 && ang < -112.5) arrow = "\u2196";
            else if (ang >= -112.5 && ang < -67.5) arrow = "\u2191";
            else arrow = "\u2197";

            res.push({
                id: w.id,
                appId: w.appId,
                glyph: ShellState.glyphForApp(w.appId),
                arrow: arrow,
                px: px,
                py: py,
                targetX: wcx - vw * 0.5,
                targetY: wcy - vh * 0.5
            });
        }
        return res;
    }

    // Click sullo sfondo per teletrasportare la camera
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.CrossCursor
        onClicked: (mouse) => {
            let halfW = (ShellState.focusedScreen ? ShellState.focusedScreen.width : 1920) * 0.5;
            let halfH = (ShellState.focusedScreen ? ShellState.focusedScreen.height : 1080) * 0.5;
            if (mapRoot.activeOut) {
                halfW = (mapRoot.activeOut.w / Math.max(0.05, mapRoot.activeOut.zoom)) * 0.5;
                halfH = (mapRoot.activeOut.h / Math.max(0.05, mapRoot.activeOut.zoom)) * 0.5;
            }
            const wx = mapRoot.toWorldX(mouse.x) - halfW;
            const wy = mapRoot.toWorldY(mouse.y) - halfH;
            ShellState.jumpTo(wx, wy);
            if (mapRoot.closeOnAction) ShellState.closeAll();
        }
    }

    // Assi cartesiani origine [0, 0]
    Rectangle {
        x: mapRoot.toMapX(0)
        y: 0
        width: 1
        height: parent.height
        color: Theme.outlineVariant
        opacity: 0.45
    }
    Rectangle {
        x: 0
        y: mapRoot.toMapY(0)
        width: parent.width
        height: 1
        color: Theme.outlineVariant
        opacity: 0.45
    }
    Rectangle {
        x: mapRoot.toMapX(0) - 5
        y: mapRoot.toMapY(0) - 5
        width: 10
        height: 10
        radius: 5
        color: Theme.tertiary
    }

    // Bookmark spaziali
    Repeater {
        model: ShellState.bookmarks
        delegate: Rectangle {
            required property var modelData
            x: mapRoot.toMapX(modelData.x) - 10
            y: mapRoot.toMapY(modelData.y) - 10
            width: 20
            height: 20
            radius: 10
            color: Theme.surfaceHigh
            border.width: 1
            border.color: Theme.outlineVariant
            opacity: 0.9

            Text {
                anchors.centerIn: parent
                text: modelData.key
                color: Theme.fgOnSurfaceVariant
                font.family: Theme.mono
                font.pixelSize: 9
                font.bold: true
            }
        }
    }

    // Finestre interattive (Click = focus, Drag = sposta sul canvas, DX = chiudi)
    Repeater {
        model: ShellState.canvasWindows
        delegate: Rectangle {
            id: winRect
            required property var modelData
            property bool dragging: false
            property real dragStartX: 0
            property real dragStartY: 0
            property real origMapX: 0
            property real origMapY: 0

            x: dragging ? x : mapRoot.toMapX(modelData.x)
            y: dragging ? y : mapRoot.toMapY(modelData.y)
            width: Math.max(24, modelData.w * mapRoot.scaleFactor)
            height: Math.max(16, modelData.h * mapRoot.scaleFactor)
            radius: 6
            z: dragging ? 20 : (modelData.active ? 5 : 2)
            color: dragging ? Theme.tertiaryContainer : (modelData.active ? Theme.primaryContainer : (winMa.containsMouse ? Theme.surfaceMax : Theme.surfaceHigh))
            border.width: (dragging || modelData.active) ? 1.5 : 1
            border.color: dragging ? Theme.tertiary : (modelData.active ? Theme.primary : Theme.outlineVariant)

            Behavior on x { enabled: Config.animationsEnabled && !winRect.dragging; NumberAnimation { duration: Motion.dur(160); easing.type: Easing.OutCubic } }
            Behavior on y { enabled: Config.animationsEnabled && !winRect.dragging; NumberAnimation { duration: Motion.dur(160); easing.type: Easing.OutCubic } }

            Text {
                anchors.centerIn: parent
                width: parent.width - 4
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: modelData.appId
                color: winRect.dragging ? Theme.fgOnTertiaryContainer : (modelData.active ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface)
                font.family: Theme.font
                font.pixelSize: 8
                font.bold: modelData.active || winRect.dragging
            }

            MouseArea {
                id: winMa
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: winRect.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                onPressed: (mouse) => {
                    if (mouse.button !== Qt.LeftButton) return;
                    winRect.dragStartX = mouse.x;
                    winRect.dragStartY = mouse.y;
                    winRect.origMapX = winRect.x;
                    winRect.origMapY = winRect.y;
                    winRect.dragging = false;
                }

                onPositionChanged: (mouse) => {
                    if (!(pressedButtons & Qt.LeftButton)) return;
                    const dx = mouse.x - winRect.dragStartX;
                    const dy = mouse.y - winRect.dragStartY;
                    if (!winRect.dragging && (Math.abs(dx) > 4 || Math.abs(dy) > 4)) {
                        winRect.dragging = true;
                    }
                    if (winRect.dragging) {
                        winRect.x = winRect.origMapX + dx;
                        winRect.y = winRect.origMapY + dy;
                    }
                }

                onReleased: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        ShellState.closeWindowId(modelData.id);
                        return;
                    }
                    if (winRect.dragging) {
                        const wx = mapRoot.toWorldX(winRect.x);
                        const wy = mapRoot.toWorldY(winRect.y);
                        winRect.dragging = false;
                        // driftwm msg move accetta il centro del frame visibile
                        ShellState.moveWindowId(modelData.id, wx + modelData.w * 0.5, wy + modelData.h * 0.5);
                    } else {
                        ShellState.focusWindowId(modelData.id);
                        if (mapRoot.closeOnAction) ShellState.closeAll();
                    }
                }
            }
        }
    }

    // Viewport monitor attivi
    Repeater {
        model: ShellState.canvasOutputs
        delegate: Rectangle {
            required property var modelData
            x: mapRoot.toMapX(modelData.camX)
            y: mapRoot.toMapY(modelData.camY)
            width: Math.max(24, (modelData.w / Math.max(0.05, modelData.zoom)) * mapRoot.scaleFactor)
            height: Math.max(16, (modelData.h / Math.max(0.05, modelData.zoom)) * mapRoot.scaleFactor)
            radius: 8
            z: 8
            color: "transparent"
            border.width: 2
            border.color: modelData.active ? Theme.primary : Theme.tertiary

            Behavior on x { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(160); easing.type: Easing.OutCubic } }
            Behavior on y { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(160); easing.type: Easing.OutCubic } }
            Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(160); easing.type: Easing.OutCubic } }
            Behavior on height { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(160); easing.type: Easing.OutCubic } }

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 3
                width: outLbl.implicitWidth + 8
                height: 13
                radius: 5
                color: modelData.active ? Theme.primary : Theme.tertiary
                Text {
                    id: outLbl
                    anchors.centerIn: parent
                    text: modelData.name
                    color: Theme.fgOnPrimary
                    font.family: Theme.mono
                    font.pixelSize: 8
                    font.bold: true
                }
            }
        }
    }

    // Indicatori direzionali per finestre fuori schermo
    Repeater {
        model: mapRoot.offscreenIndicators
        delegate: Rectangle {
            required property var modelData
            x: modelData.px - width * 0.5
            y: modelData.py - height * 0.5
            width: indRow.implicitWidth + 10
            height: 20
            radius: 10
            z: 15
            color: indMa.containsMouse ? Theme.primary : Theme.surfaceLow
            border.width: 1
            border.color: Theme.primary

            Row {
                id: indRow
                anchors.centerIn: parent
                spacing: 3
                Text {
                    text: modelData.arrow
                    color: indMa.containsMouse ? Theme.fgOnPrimary : Theme.primary
                    font.family: Theme.mono
                    font.pixelSize: 10
                    font.bold: true
                }
                Text {
                    text: modelData.glyph
                    color: indMa.containsMouse ? Theme.fgOnPrimary : Theme.fgOnSurface
                    font.family: Theme.mono
                    font.pixelSize: 10
                }
            }

            MouseArea {
                id: indMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    ShellState.jumpTo(modelData.targetX, modelData.targetY);
                    if (mapRoot.closeOnAction) ShellState.closeAll();
                }
            }
        }
    }

    // Pillola info in basso a destra
    Rectangle {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10
        width: hintLbl.implicitWidth + 14
        height: 20
        radius: 10
        z: 12
        color: Theme.surfaceLow
        opacity: 0.92

        Text {
            id: hintLbl
            anchors.centerIn: parent
            text: `${ShellState.canvasWindows.length} ${I18n.s.windowsHint}`
            color: Theme.fgOnSurfaceVariant
            font.family: Theme.font
            font.pixelSize: 9
        }
    }
}
