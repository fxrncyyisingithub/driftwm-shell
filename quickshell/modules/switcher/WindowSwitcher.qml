import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: swWin
        required property var modelData
        screen: modelData

        readonly property bool activeHere: ShellState.switcherOpen && ShellState.isFocusedScreen(modelData)

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: activeHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: activeHere || swCard.prog > 0.01

        property int selectedIndex: 0

        readonly property var items: {
            const wins = ShellState.canvasWindows || [];
            const out = [];
            const cx = ShellState.camX + (modelData ? modelData.width * 0.5 : 960);
            const cy = ShellState.camY + (modelData ? modelData.height * 0.5 : 540);

            for (let i = 0; i < wins.length; i++) {
                const w = wins[i];
                if (!w || w.widget) continue;
                const wcx = w.x + w.w * 0.5;
                const wcy = w.y + w.h * 0.5;
                const dx = wcx - cx;
                const dy = wcy - cy;
                const dist = Math.round(Math.sqrt(dx * dx + dy * dy));

                let dir = "\u25cf";
                if (dist > 350) {
                    const ang = Math.atan2(dy, dx) * 180.0 / Math.PI;
                    if (ang >= -22.5 && ang < 22.5) dir = "\u2192";
                    else if (ang >= 22.5 && ang < 67.5) dir = "\u2198";
                    else if (ang >= 67.5 && ang < 112.5) dir = "\u2193";
                    else if (ang >= 112.5 && ang < 157.5) dir = "\u2199";
                    else if (ang >= 157.5 || ang < -157.5) dir = "\u2190";
                    else if (ang >= -157.5 && ang < -112.5) dir = "\u2196";
                    else if (ang >= -112.5 && ang < -67.5) dir = "\u2191";
                    else dir = "\u2197";
                }

                out.push({
                    id: w.id,
                    appId: w.appId || "app",
                    title: w.title || w.appId || "Window",
                    x: Math.round(w.x),
                    y: Math.round(w.y),
                    active: !!w.active,
                    dist: dist,
                    dir: dir,
                    glyph: ShellState.glyphForApp(w.appId)
                });
            }
            return out;
        }

        onActiveHereChanged: {
            if (activeHere) {
                selectedIndex = items.length > 1 ? 1 : 0;
            }
        }

        function activateSelected() {
            if (items.length === 0) {
                ShellState.closeAll();
                return;
            }
            const idx = Math.max(0, Math.min(selectedIndex, items.length - 1));
            const target = items[idx];
            ShellState.closeAll();
            if (target) ShellState.focusWindowId(target.id);
        }

        Item {
            anchors.fill: parent
            focus: swWin.activeHere

            Keys.onPressed: (ev) => {
                const len = swWin.items.length;
                if (ev.key === Qt.Key_Escape) {
                    ShellState.closeAll();
                    ev.accepted = true;
                } else if (ev.key === Qt.Key_Tab || ev.key === Qt.Key_Down || ev.key === Qt.Key_Right) {
                    if (len > 0) swWin.selectedIndex = (swWin.selectedIndex + 1) % len;
                    ev.accepted = true;
                } else if (ev.key === Qt.Key_Backtab || ev.key === Qt.Key_Up || ev.key === Qt.Key_Left) {
                    if (len > 0) swWin.selectedIndex = (swWin.selectedIndex - 1 + len) % len;
                    ev.accepted = true;
                } else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) {
                    swWin.activateSelected();
                    ev.accepted = true;
                } else if (ev.key === Qt.Key_Delete && len > 0) {
                    const target = swWin.items[swWin.selectedIndex];
                    if (target) ShellState.closeWindowId(target.id);
                    ev.accepted = true;
                }
            }

            Rectangle {
                anchors.fill: parent; color: "#88000000"; opacity: swCard.prog
                MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
            }

            Rectangle {
                id: swCard
                property real prog: swWin.activeHere ? 1.0 : 0.0
                Behavior on prog { enabled: Config.animationsEnabled;
                    NumberAnimation {
                        duration: swWin.activeHere ? Motion.medium1 : Motion.short3
                        easing.type: swWin.activeHere ? Motion.emphasizedDecelerate : Motion.standardIn
                    }
                }

                anchors.centerIn: parent
                width: Math.min(parent.width - 80, 620)
                height: Math.min(parent.height - 120, 96 + Math.max(1, swWin.items.length) * 58)
                radius: Theme.shapeXL
                color: Theme.surfaceLow
                border.width: 1; border.color: Theme.outlineVariant
                opacity: prog; scale: 0.93 + 0.07 * prog

                MouseArea { anchors.fill: parent }

                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 18; spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "󰖯  " + I18n.s.switcherTitle
                            color: Theme.primary; font.family: Theme.font; font.pixelSize: 12; font.bold: true
                            Layout.fillWidth: true
                        }
                        Text {
                            text: `${swWin.items.length} · Tab / Enter`
                            color: Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 10
                        }
                    }

                    ListView {
                        id: swList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 6
                        currentIndex: swWin.selectedIndex
                        model: swWin.items

                        highlightFollowsCurrentItem: true
                        highlightMoveDuration: Motion.dur(150)
                        highlight: Rectangle { radius: 18; color: Theme.secondaryContainer }

                        delegate: Item {
                            required property var modelData
                            required property int index
                            property bool isSel: index === swWin.selectedIndex

                            width: swList.width
                            height: 52

                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 12

                                Rectangle {
                                    implicitWidth: 36; implicitHeight: 36; radius: parent.parent.isSel ? 18 : 12
                                    color: parent.parent.isSel ? Theme.primaryContainer : Theme.surfaceHigh

                                    property string resolvedIcon: {
                                        const alt = (modelData.appId.toLowerCase() === "zen") ? "zen-browser" : modelData.appId;
                                        const entry = DesktopEntries.heuristicLookup(alt) || DesktopEntries.heuristicLookup(modelData.appId);
                                        if (entry && entry.icon) {
                                            const p = Quickshell.iconPath(entry.icon, true);
                                            if (p !== "") return p;
                                        }
                                        return Quickshell.iconPath(alt, true) || Quickshell.iconPath(modelData.appId, true);
                                    }

                                    Image {
                                        id: swIco
                                        visible: parent.resolvedIcon !== "" && status === Image.Ready
                                        anchors.centerIn: parent; width: 20; height: 20; sourceSize: Qt.size(24, 24)
                                        source: parent.resolvedIcon
                                    }
                                    Text {
                                        visible: !swIco.visible
                                        anchors.centerIn: parent; text: modelData.glyph
                                        color: parent.parent.parent.isSel ? Theme.fgOnPrimaryContainer : Theme.primary
                                        font.family: Theme.mono; font.pixelSize: 16
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 1
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.title
                                        color: parent.parent.parent.isSel ? Theme.fgOnSecondaryContainer : Theme.fgOnSurface
                                        font.family: Theme.font; font.pixelSize: 12; font.bold: true
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: `${modelData.appId}  ·  [${modelData.x}, ${modelData.y}]`
                                        color: parent.parent.parent.isSel ? Theme.secondary : Theme.fgOnSurfaceVariant
                                        font.family: Theme.mono; font.pixelSize: 10
                                        elide: Text.ElideRight
                                    }
                                }

                                Rectangle {
                                    implicitWidth: dirTxt.implicitWidth + 14; implicitHeight: 24; radius: 12
                                    color: parent.parent.isSel ? Theme.primary : Theme.surfaceHigh
                                    Text {
                                        id: dirTxt
                                        anchors.centerIn: parent
                                        text: modelData.dist <= 350 ? `${modelData.dir} ${I18n.s.currentWindow}` : `${modelData.dir} ${modelData.dist}px`
                                        color: parent.parent.parent.isSel ? Theme.fgOnPrimary : Theme.fgOnSurfaceVariant
                                        font.family: Theme.mono; font.pixelSize: 10; font.bold: true
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onEntered: swWin.selectedIndex = index
                                onClicked: {
                                    swWin.selectedIndex = index;
                                    swWin.activateSelected();
                                }
                            }
                        }

                        Text {
                            visible: swWin.items.length === 0
                            anchors.centerIn: parent
                            text: I18n.s.noResults
                            color: Theme.fgOnSurfaceVariant
                            font.family: Theme.font; font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }
}
