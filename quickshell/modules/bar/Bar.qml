import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: barWindow
        required property var modelData
        screen: modelData

        anchors { top: Config.barPosition !== "bottom"; bottom: Config.barPosition === "bottom"; left: true; right: true }
        implicitHeight: Config.barHeight
        color: "transparent"

        Item {
            anchors.fill: parent
            anchors.topMargin: 8
            anchors.leftMargin: 14
            anchors.rightMargin: 14

            // === SINISTRA: FAB + Bookmarks + Taskbar ===
            RowLayout {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                // Launcher FAB
                Rectangle {
                    visible: Config.barShowLogo
                    implicitWidth: 38; implicitHeight: 38
                    radius: fabM.pressed ? 12 : (fabM.containsMouse ? 15 : 19)
                    color: fabM.containsMouse ? Theme.primary : Theme.primaryContainer
                    scale: fabM.pressed ? 0.90 : (fabM.containsMouse ? 1.05 : 1.0)
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(160) } }
                    Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(180); easing.type: Easing.OutBack } }
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.35 } }

                    Text { anchors.centerIn: parent; text: Config.logoGlyph; color: fabM.containsMouse ? Theme.fgOnPrimary : Theme.fgOnPrimaryContainer; font.family: Theme.font; font.pixelSize: 17 }
                    MouseArea {
                        id: fabM; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor
                        onClicked: (m) => {
                            if (m.button === Qt.RightButton) ShellState.toggleDashboard();
                            else ShellState.toggleLauncher();
                        }
                    }
                }

                // Dashboard Quick Button
                Rectangle {
                    implicitWidth: 38; implicitHeight: 38
                    radius: ShellState.dashboardOpen ? 14 : 19
                    color: ShellState.dashboardOpen ? Theme.secondaryContainer : (dashM.containsMouse ? Theme.surfaceHigh : Theme.surfaceContainer)
                    scale: dashM.pressed ? 0.92 : 1.0
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(160) } }
                    Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(180); easing.type: Easing.OutBack } }

                    Text { anchors.centerIn: parent; text: "󰕮"; color: ShellState.dashboardOpen ? Theme.fgOnSecondaryContainer : Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 15 }
                    MouseArea {
                        id: dashM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: ShellState.toggleDashboard()
                    }
                }

                // Jump-Pad Zone Canvas [1..4]
                Rectangle {
                    visible: Config.barShowBookmarks
                    implicitHeight: 38
                    implicitWidth: bmRow.implicitWidth + 10
                    radius: 19
                    color: Theme.surfaceContainer

                    Row {
                        id: bmRow
                        anchors.centerIn: parent
                        spacing: 3

                        Repeater {
                            model: ShellState.bookmarks
                            delegate: Rectangle {
                                required property var modelData
                                property bool isNear: Math.abs(ShellState.camX - modelData.x) < 1100 && Math.abs(ShellState.camY - modelData.y) < 850
                                implicitWidth: isNear ? (bmLbl.implicitWidth + 18) : 28
                                implicitHeight: 28
                                radius: 14
                                color: isNear ? Theme.primaryContainer : (bmM.containsMouse ? Theme.surfaceHigh : "transparent")
                                Behavior on implicitWidth { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(220); easing.type: Easing.OutExpo } }
                                Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(160) } }

                                Text {
                                    id: bmLbl
                                    anchors.centerIn: parent
                                    text: parent.isNear ? `${modelData.icon} ${modelData.label}` : modelData.key
                                    color: parent.isNear ? Theme.fgOnPrimaryContainer : Theme.fgOnSurfaceVariant
                                    font.family: Theme.font; font.pixelSize: 10; font.bold: parent.isNear
                                }
                                MouseArea {
                                    id: bmM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: ShellState.jumpTo(modelData.x, modelData.y)
                                }
                            }
                        }
                    }
                }

                // Taskbar Wayland
                Rectangle {
                    visible: Config.barShowTasks && ToplevelManager.toplevels.values.length > 0
                    implicitHeight: 38
                    implicitWidth: Math.min(440, taskRow.implicitWidth + 10)
                    radius: 19
                    color: Theme.surfaceContainer
                    clip: true
                    Behavior on implicitWidth { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(240); easing.type: Easing.OutExpo } }

                    Row {
                        id: taskRow
                        anchors.centerIn: parent
                        spacing: 4

                        Repeater {
                            model: ToplevelManager.toplevels
                            delegate: Rectangle {
                                required property var modelData
                                property string resolvedIcon: {
                                    const id = modelData.appId || "";
                                    const alt = (id.toLowerCase() === "zen") ? "zen-browser" : id;
                                    const entry = DesktopEntries.heuristicLookup(alt) || DesktopEntries.heuristicLookup(id);
                                    if (entry && entry.icon) {
                                        const p = Quickshell.iconPath(entry.icon, true);
                                        if (p !== "") return p;
                                    }
                                    return Quickshell.iconPath(alt, true) || Quickshell.iconPath(id, true);
                                }

                                implicitHeight: 30
                                implicitWidth: itemRow.implicitWidth + 16
                                radius: modelData.activated ? 15 : 11
                                color: modelData.activated ? Theme.secondaryContainer : (wM.containsMouse ? Theme.surfaceHigh : "transparent")
                                scale: wM.pressed ? 0.93 : 1.0
                                Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(160) } }
                                Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(180); easing.type: Easing.OutBack } }
                                Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.38 } }

                                Row {
                                    id: itemRow
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Image {
                                        id: aImg
                                        visible: resolvedIcon !== "" && status === Image.Ready
                                        width: 15; height: 15; sourceSize: Qt.size(16, 16)
                                        anchors.verticalCenter: parent.verticalCenter
                                        source: resolvedIcon
                                    }
                                    Text {
                                        visible: !aImg.visible
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: ShellState.glyphForApp(modelData.appId)
                                        color: modelData.activated ? Theme.primary : Theme.fgOnSurfaceVariant
                                        font.family: Theme.font; font.pixelSize: 14
                                    }
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.appId || "app"
                                        color: modelData.activated ? Theme.fgOnSecondaryContainer : Theme.fgOnSurfaceVariant
                                        font.family: Theme.font; font.pixelSize: 11; font.bold: modelData.activated
                                    }
                                }

                                MouseArea {
                                    id: wM; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton; cursorShape: Qt.PointingHandCursor
                                    onClicked: (m) => {
                                        if (m.button === Qt.MiddleButton) modelData.close();
                                        else modelData.activate();
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // === CENTRO: Orologio (Click -> Dashboard) + Mini-Media Pill ===
            RowLayout {
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    implicitHeight: 38
                    implicitWidth: cRow.implicitWidth + 26
                    radius: 19
                    color: (ShellState.clockPopoverOpen && ShellState.clockPopoverScreen === barWindow.modelData) ? Theme.primaryContainer : (cM.containsMouse ? Theme.surfaceHigh : Theme.surfaceContainer)
                    scale: cM.pressed ? 0.94 : 1.0
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(180) } }
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.38 } }

                    Row {
                        id: cRow
                        anchors.centerIn: parent
                        spacing: 9

                        Text { anchors.verticalCenter: parent.verticalCenter; text: I18n.formatTime(ShellState.now, Config.clockFormat); color: (ShellState.clockPopoverOpen && ShellState.clockPopoverScreen === barWindow.modelData) ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 13; font.bold: true }
                        Rectangle { width: 4; height: 4; radius: 2; anchors.verticalCenter: parent.verticalCenter; color: Theme.primary }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: I18n.locale.toString(ShellState.now, "ddd dd MMM"); color: (ShellState.clockPopoverOpen && ShellState.clockPopoverScreen === barWindow.modelData) ? Theme.fgOnPrimaryContainer : Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 11 }
                    }

                    MouseArea {
                        id: cM; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor
                        onClicked: (m) => {
                            if (m.button === Qt.RightButton) ShellState.toggleDashboard();
                            else ShellState.toggleClockPopover(barWindow.modelData);
                        }
                    }
                }

                // Mini-Media Pill Live (appare solo quando suona qualcosa)
                Rectangle {
                    visible: Config.barShowMedia && ShellState.activePlayer !== null && ShellState.activePlayer.trackTitle !== ""
                    implicitHeight: 38
                    implicitWidth: Math.min(210, mmRow.implicitWidth + 22)
                    radius: 19
                    color: (ShellState.mediaPopoverOpen && ShellState.mediaPopoverScreen === barWindow.modelData) ? Theme.tertiaryContainer : (mmM.containsMouse ? Theme.surfaceHigh : Theme.surfaceContainer)
                    clip: true
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(160) } }

                    Row {
                        id: mmRow
                        anchors.centerIn: parent
                        spacing: 7
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: (ShellState.activePlayer && ShellState.activePlayer.isPlaying) ? "󰏤" : "󰐊"
                            color: Theme.tertiary; font.family: Theme.font; font.pixelSize: 13
                        }
                        Row {
                            visible: CavaService.active
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            height: 14
                            Repeater {
                                model: CavaService.bars.slice(0, 5)
                                delegate: Rectangle {
                                    required property real modelData
                                    anchors.bottom: parent.bottom
                                    width: 2.5
                                    height: Math.max(3, Math.min(14, (modelData / 100.0) * 14))
                                    radius: 1.25
                                    color: Theme.tertiary
                                    Behavior on height { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(75) } }
                                }
                            }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(145, implicitWidth)
                            elide: Text.ElideRight
                            text: ShellState.activePlayer ? ShellState.activePlayer.trackTitle : ""
                            color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11; font.bold: true
                        }
                    }

                    MouseArea {
                        id: mmM; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton; cursorShape: Qt.PointingHandCursor
                        onClicked: (m) => {
                            if (m.button === Qt.MiddleButton) {
                                if (ShellState.activePlayer && ShellState.activePlayer.canTogglePlaying) ShellState.activePlayer.togglePlaying();
                            } else {
                                ShellState.toggleMediaPopover(barWindow.modelData);
                            }
                        }
                        onWheel: (w) => {
                            if (!ShellState.activePlayer) return;
                            if (w.angleDelta.y > 0 && ShellState.activePlayer.canGoNext) ShellState.activePlayer.next();
                            else if (w.angleDelta.y < 0 && ShellState.activePlayer.canGoPrevious) ShellState.activePlayer.previous();
                        }
                    }
                }
            }

            // === DESTRA: Radar Minimappa + SystemTray Nativo + Pillola Sistema ===
            RowLayout {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                // Chip Canvas (SX -> Minimappa 2D | DX -> Fit All | Mid -> [0,0])
                Rectangle {
                    visible: Config.barShowCanvas
                    implicitHeight: 38
                    implicitWidth: rRow.implicitWidth + 22
                    radius: 19
                    color: ShellState.minimapOpen ? Theme.tertiaryContainer : (rM.containsMouse ? Theme.surfaceHigh : Theme.surfaceContainer)
                    scale: rM.pressed ? 0.93 : 1.0
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(160) } }
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.38 } }

                    Row {
                        id: rRow; anchors.centerIn: parent; spacing: 6
                        Text { anchors.verticalCenter: parent.verticalCenter; text: "󰆾"; color: ShellState.minimapOpen ? Theme.fgOnTertiaryContainer : Theme.tertiary; font.family: Theme.font; font.pixelSize: 13 }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: `${ShellState.camX}, ${ShellState.camY} · ${ShellState.zoomPct}%`; color: ShellState.minimapOpen ? Theme.fgOnTertiaryContainer : Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11; font.bold: true }
                    }

                    MouseArea {
                        id: rM; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor
                        onClicked: (m) => {
                            if (m.button === Qt.RightButton) Quickshell.execDetached(["driftwm", "msg", "action", "zoom-to-fit"]);
                            else if (m.button === Qt.MiddleButton) ShellState.jumpTo(0, 0);
                            else ShellState.toggleMinimap();
                        }
                    }
                }

                // SystemTray Nativo Wayland (Steam, Discord, ecc.)
                Rectangle {
                    visible: Config.barShowTray && SystemTray.items.values.length > 0
                    implicitHeight: 38
                    implicitWidth: trayRow.implicitWidth + 16
                    radius: 19
                    color: Theme.surfaceContainer

                    Row {
                        id: trayRow
                        anchors.centerIn: parent
                        spacing: 8

                        Repeater {
                            model: SystemTray.items
                            delegate: Item {
                                required property var modelData
                                width: 18; height: 18

                                Image {
                                    anchors.fill: parent
                                    source: modelData.icon
                                    sourceSize: Qt.size(18, 18)
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: (mouse) => {
                                        if (mouse.button === Qt.RightButton || modelData.onlyMenu) {
                                            const p = mapToItem(null, mouse.x, mouse.y);
                                            modelData.display(barWindow, Math.round(p.x), Math.round(p.y));
                                        } else {
                                            modelData.activate();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Pillola Unificata Sistema (Wi-Fi + Audio + DND)
                Rectangle {
                    visible: Config.barShowStatus
                    property bool activeState: ShellState.controlOpen && ShellState.controlScreen === barWindow.modelData
                    implicitHeight: 38
                    implicitWidth: sysRow.implicitWidth + 24
                    radius: activeState ? 15 : 19
                    color: activeState ? Theme.primaryContainer : (sM.containsMouse ? Theme.surfaceHigh : Theme.surfaceContainer)
                    scale: sM.pressed ? 0.94 : 1.0
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(180) } }
                    Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(200); easing.type: Easing.OutBack } }
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.38 } }

                    Row {
                        id: sysRow; anchors.centerIn: parent; spacing: 11

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: ShellState.netType === "wifi" ? "󰖩" : (ShellState.netType === "ethernet" ? "󰈀" : "󰤭")
                            color: ShellState.netType === "none" ? Theme.error : (parent.parent.activeState ? Theme.fgOnPrimaryContainer : Theme.primary)
                            font.family: Theme.font; font.pixelSize: 15
                        }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter; spacing: 5
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: ShellState.isMuted ? "󰖁" : (ShellState.volPct < 35 ? "󰕿" : (ShellState.volPct < 70 ? "󰖀" : "󰕾"))
                                color: ShellState.isMuted ? Theme.error : (parent.parent.parent.activeState ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface)
                                font.family: Theme.font; font.pixelSize: 15
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: ShellState.isMuted ? I18n.s.muteShort : `${ShellState.volPct}%`
                                color: ShellState.isMuted ? Theme.error : (parent.parent.parent.activeState ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface)
                                font.family: Theme.font; font.pixelSize: 11; font.bold: true
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: ShellState.dndEnabled ? "󰂛" : "󰂚"
                            color: ShellState.dndEnabled ? Theme.tertiary : (parent.parent.activeState ? Theme.fgOnPrimaryContainer : Theme.fgOnSurfaceVariant)
                            font.family: Theme.font; font.pixelSize: 14
                        }
                    }

                    MouseArea {
                        id: sM; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor
                        onClicked: (m) => {
                            if (m.button === Qt.MiddleButton) ShellState.toggleMute();
                            else if (m.button === Qt.RightButton) ShellState.toggleNotifications();
                            else ShellState.toggleControl(barWindow.modelData);
                        }
                        onWheel: (w) => ShellState.setVolume(ShellState.volPct + (w.angleDelta.y > 0 ? 5 : -5))
                    }
                }
            }
        }

        ControlCenter {
            anchorBar: barWindow
            monitorData: barWindow.modelData
        }
    }
}
