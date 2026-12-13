import QtQuick
import "."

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
            const vw = o.w / o.zoom;
            const vh = o.h / o.zoom;
            minX = Math.min(minX, o.camX - 300);
            maxX = Math.max(maxX, o.camX + vw + 300);
            minY = Math.min(minY, o.camY - 300);
            maxY = Math.max(maxY, o.camY + vh + 300);
        }
        return { minX: minX, maxX: maxX, minY: minY, maxY: maxY };
    }

    property real pad: 14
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

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.CrossCursor
        onClicked: (mouse) => {
            let halfW = (ShellState.focusedScreen ? ShellState.focusedScreen.width : 1920) * 0.5;
            let halfH = (ShellState.focusedScreen ? ShellState.focusedScreen.height : 1080) * 0.5;
            for (let i = 0; i < ShellState.canvasOutputs.length; i++) {
                const o = ShellState.canvasOutputs[i];
                if (o.active || i === 0) {
                    halfW = (o.w / o.zoom) * 0.5;
                    halfH = (o.h / o.zoom) * 0.5;
                    if (o.active) break;
                }
            }
            const wx = mapRoot.toWorldX(mouse.x) - halfW;
            const wy = mapRoot.toWorldY(mouse.y) - halfH;
            ShellState.jumpTo(wx, wy);
            if (mapRoot.closeOnAction) ShellState.closeAll();
        }
    }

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
            opacity: 0.85

            Text {
                anchors.centerIn: parent
                text: modelData.key
                color: Theme.fgOnSurfaceVariant
                font.family: Theme.font
                font.pixelSize: 9
                font.bold: true
            }
        }
    }

    Repeater {
        model: ShellState.canvasWindows
        delegate: Rectangle {
            required property var modelData
            x: mapRoot.toMapX(modelData.x)
            y: mapRoot.toMapY(modelData.y)
            width: Math.max(20, modelData.w * mapRoot.scaleFactor)
            height: Math.max(14, modelData.h * mapRoot.scaleFactor)
            radius: 6
            color: modelData.active ? Theme.primaryContainer : Theme.surfaceHigh
            border.width: modelData.active ? 1.5 : 1
            border.color: modelData.active ? Theme.primary : Theme.outlineVariant

            Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

            Text {
                anchors.centerIn: parent
                width: parent.width - 4
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: modelData.appId
                color: modelData.active ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface
                font.family: Theme.font
                font.pixelSize: 8
                font.bold: modelData.active
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    ShellState.focusWindowId(modelData.id);
                    if (mapRoot.closeOnAction) ShellState.closeAll();
                }
            }
        }
    }

    Repeater {
        model: ShellState.canvasOutputs
        delegate: Rectangle {
            required property var modelData
            x: mapRoot.toMapX(modelData.camX)
            y: mapRoot.toMapY(modelData.camY)
            width: Math.max(24, (modelData.w / modelData.zoom) * mapRoot.scaleFactor)
            height: Math.max(16, (modelData.h / modelData.zoom) * mapRoot.scaleFactor)
            radius: 8
            color: "transparent"
            border.width: 2
            border.color: modelData.active ? Theme.primary : Theme.tertiary

            Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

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
                    font.family: Theme.font
                    font.pixelSize: 8
                    font.bold: true
                }
            }
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10
        width: hintLbl.implicitWidth + 14
        height: 20
        radius: 10
        color: Theme.surfaceLow
        opacity: 0.9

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
