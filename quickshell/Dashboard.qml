import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "."

PanelWindow {
    id: dashWin
    screen: ShellState.focusedScreen

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: ShellState.dashboardOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: ShellState.dashboardOpen || card.prog > 0.01

    property int calOffsetMonths: 0
    property date calDate: new Date(ShellState.now.getFullYear(), ShellState.now.getMonth() + calOffsetMonths, 1)
    property var calDays: {
        const y = calDate.getFullYear();
        const m = calDate.getMonth();
        const firstDay = (new Date(y, m, 1).getDay() + 6) % 7;
        const daysInMonth = new Date(y, m + 1, 0).getDate();
        const today = ShellState.now;
        const arr = [];
        for (let i = 0; i < firstDay; i++) arr.push({ num: "", today: false });
        for (let d = 1; d <= daysInMonth; d++) {
            arr.push({
                num: String(d),
                today: (d === today.getDate() && m === today.getMonth() && y === today.getFullYear())
            });
        }
        return arr;
    }

    Item {
        anchors.fill: parent
        focus: ShellState.dashboardOpen
        Keys.onEscapePressed: ShellState.closeAll()

        Rectangle {
            anchors.fill: parent
            color: "#99000000"
            opacity: card.prog
            MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
        }

        Rectangle {
            id: card
            property real prog: ShellState.dashboardOpen ? 1.0 : 0.0
            Behavior on prog { NumberAnimation { duration: ShellState.dashboardOpen ? 300 : 180; easing.type: ShellState.dashboardOpen ? Easing.OutExpo : Easing.InCubic } }

            anchors.centerIn: parent
            width: Math.min(parent.width - 64, 960)
            height: Math.min(parent.height - 80, 600)
            radius: 32
            color: Theme.surfaceLow
            border.width: 1
            border.color: Theme.outlineVariant
            opacity: prog
            scale: 0.93 + 0.07 * prog

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 16

                // === 1. HEADER BAR ===
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        implicitWidth: 46; implicitHeight: 46; radius: 23
                        color: Theme.primaryContainer
                        Text { anchors.centerIn: parent; text: "󰣇"; color: Theme.fgOnPrimaryContainer; font.family: Theme.font; font.pixelSize: 22 }
                    }

                    ColumnLayout {
                        spacing: 1; Layout.fillWidth: true
                        Text {
                            text: `${Quickshell.env("USER") || "user"}@driftwm`
                            color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 15; font.bold: true
                        }
                        Text {
                            text: `Uptime ${ShellState.uptime}  ·  ${I18n.locale.toString(ShellState.now, "dddd dd MMMM yyyy")}`
                            color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 11
                        }
                    }

                    Row {
                        spacing: 8
                        Repeater {
                            model: Theme.schemes
                            delegate: Rectangle {
                                required property var modelData
                                required property int index
                                width: 28; height: 28; radius: 14
                                color: modelData.primary
                                border.width: Theme.schemeIndex === index ? 3 : 0
                                border.color: Theme.fgOnSurface
                                scale: thPick.pressed ? 0.85 : (Theme.schemeIndex === index ? 1.12 : 1.0)
                                Behavior on scale { SpringAnimation { spring: 6.0; damping: 0.38 } }
                                MouseArea { id: thPick; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Theme.setScheme(index) }
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 46; implicitHeight: 34; radius: 17
                        color: langBtn.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                        border.width: 1; border.color: Theme.outlineVariant
                        scale: langBtn.pressed ? 0.90 : 1.0
                        Behavior on scale { SpringAnimation { spring: 6.0; damping: 0.38 } }
                        Text {
                            anchors.centerIn: parent
                            text: I18n.lang.toUpperCase()
                            color: langBtn.containsMouse ? Theme.fgOnSecondaryContainer : Theme.primary
                            font.family: Theme.font; font.pixelSize: 11; font.bold: true
                        }
                        MouseArea { id: langBtn; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: I18n.toggleLang() }
                    }

                    Rectangle {
                        implicitWidth: 38; implicitHeight: 38; radius: 19
                        color: dPwr.containsMouse ? Theme.errorContainer : Theme.surfaceHigh
                        Text { anchors.centerIn: parent; text: "󰐥"; color: dPwr.containsMouse ? Theme.fgOnErrorContainer : Theme.error; font.family: Theme.font; font.pixelSize: 16 }
                        MouseArea { id: dPwr; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.togglePower() }
                    }
                }

                // === 2. CORPO A DUE COLONNE BILANCIATE ===
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 16

                    // --- COLONNA SINISTRA (350px fissi) ---
                    ColumnLayout {
                        Layout.preferredWidth: 350
                        Layout.minimumWidth: 340
                        Layout.maximumWidth: 360
                        Layout.fillHeight: true
                        spacing: 12

                        // TELEMETRIA HARDWARE
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 154
                            radius: 22
                            color: Theme.surfaceContainer

                            ColumnLayout {
                                anchors.fill: parent; anchors.margins: 14; spacing: 9

                                Text { text: "󰍛  " + I18n.s.telemetry; color: Theme.primary; font.family: Theme.font; font.pixelSize: 10; font.bold: true }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 8
                                    Text { text: "CPU"; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10; Layout.preferredWidth: 32 }
                                    Rectangle {
                                        Layout.fillWidth: true; height: 9; radius: 4.5; color: Theme.surfaceMax
                                        Rectangle {
                                            width: parent.width * (ShellState.cpuPct / 100.0); height: parent.height; radius: 4.5; color: Theme.primary
                                            Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                                        }
                                    }
                                    Text { text: `${ShellState.cpuPct}%`; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 68; horizontalAlignment: Text.AlignRight }
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 8
                                    Text { text: "RAM"; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10; Layout.preferredWidth: 32 }
                                    Rectangle {
                                        Layout.fillWidth: true; height: 9; radius: 4.5; color: Theme.surfaceMax
                                        Rectangle {
                                            width: parent.width * (ShellState.ramPct / 100.0); height: parent.height; radius: 4.5; color: Theme.secondary
                                            Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                                        }
                                    }
                                    Text { text: ShellState.ramTxt; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 68; horizontalAlignment: Text.AlignRight }
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 8
                                    Text { text: "GPU"; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10; Layout.preferredWidth: 32 }
                                    Rectangle {
                                        Layout.fillWidth: true; height: 9; radius: 4.5; color: Theme.surfaceMax
                                        Rectangle {
                                            width: parent.width * (ShellState.gpuLoad / 100.0); height: parent.height; radius: 4.5; color: Theme.tertiary
                                            Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                                        }
                                    }
                                    Text { text: `${ShellState.gpuLoad}% ${ShellState.gpuTemp}°`; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 68; horizontalAlignment: Text.AlignRight }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: `󰋊 ${I18n.s.disk} / ${ShellState.diskPct}%`; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10; Layout.fillWidth: true }
                                    Text { text: `VRAM ${ShellState.gpuVram}`; color: Theme.tertiary; font.family: Theme.font; font.pixelSize: 10 }
                                }
                            }
                        }

                        // MEDIA MPRIS
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 92
                            radius: 22
                            color: Theme.tertiaryContainer

                            RowLayout {
                                anchors.fill: parent; anchors.margins: 12; spacing: 10

                                Rectangle {
                                    implicitWidth: 64; implicitHeight: 64; radius: 16
                                    color: Theme.tertiary; clip: true
                                    Image {
                                        id: dArt; anchors.fill: parent; fillMode: Image.PreserveAspectCrop
                                        source: ShellState.activePlayer ? ShellState.activePlayer.trackArtUrl : ""
                                    }
                                    Text { visible: dArt.status !== Image.Ready; anchors.centerIn: parent; text: "󰎈"; color: Theme.fgOnPrimary; font.family: Theme.font; font.pixelSize: 24 }
                                }

                                ColumnLayout {
                                    spacing: 3; Layout.fillWidth: true
                                    Text {
                                        text: ShellState.activePlayer && ShellState.activePlayer.trackTitle ? ShellState.activePlayer.trackTitle : I18n.s.noPlayback
                                        color: Theme.fgOnTertiaryContainer; font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                        elide: Text.ElideRight; Layout.fillWidth: true
                                    }
                                    Text {
                                        text: ShellState.activePlayer ? (ShellState.activePlayer.trackArtist || ShellState.activePlayer.identity) : I18n.s.startMediaHint
                                        color: Theme.tertiary; font.family: Theme.font; font.pixelSize: 10
                                        elide: Text.ElideRight; Layout.fillWidth: true
                                    }
                                    Row {
                                        spacing: 8; Layout.topMargin: 2
                                        Text {
                                            text: "󰒮"; color: Theme.fgOnTertiaryContainer; font.family: Theme.font; font.pixelSize: 15
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoPrevious) ShellState.activePlayer.previous() }
                                        }
                                        Text {
                                            text: (ShellState.activePlayer && ShellState.activePlayer.isPlaying) ? "󰏤" : "󰐊"
                                            color: Theme.tertiary; font.family: Theme.font; font.pixelSize: 16
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canTogglePlaying) ShellState.activePlayer.togglePlaying() }
                                        }
                                        Text {
                                            text: "󰒭"; color: Theme.fgOnTertiaryContainer; font.family: Theme.font; font.pixelSize: 15
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoNext) ShellState.activePlayer.next() }
                                        }
                                    }
                                }
                            }
                        }

                        // CALENDARIO INTERATTIVO
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 22
                            color: Theme.surfaceContainer

                            ColumnLayout {
                                anchors.fill: parent; anchors.margins: 14; spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: I18n.locale.toString(dashWin.calDate, "MMMM yyyy").toUpperCase()
                                        color: Theme.primary; font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: "󰅁"; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 14
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: dashWin.calOffsetMonths -= 1 }
                                    }
                                    Text {
                                        text: "•"; color: Theme.primary; font.family: Theme.font; font.pixelSize: 12
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: dashWin.calOffsetMonths = 0 }
                                    }
                                    Text {
                                        text: "󰅂"; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 14
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: dashWin.calOffsetMonths += 1 }
                                    }
                                }

                                GridLayout {
                                    Layout.fillWidth: true; columns: 7; columnSpacing: 2; rowSpacing: 2
                                    Repeater {
                                        model: I18n.s.weekDays
                                        delegate: Text {
                                            required property string modelData
                                            Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter
                                            text: modelData; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 9; font.bold: true
                                        }
                                    }
                                    Repeater {
                                        model: dashWin.calDays
                                        delegate: Rectangle {
                                            required property var modelData
                                            Layout.fillWidth: true; implicitHeight: 20; radius: 10
                                            color: modelData.today ? Theme.primary : "transparent"
                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.num
                                                color: modelData.today ? Theme.fgOnPrimary : Theme.fgOnSurface
                                                font.family: Theme.font; font.pixelSize: 10; font.bold: modelData.today
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // --- COLONNA DESTRA: Minimappa 2D + Bookmarks + Utility Dock ---
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 12

                        CanvasMinimap {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            closeOnAction: true
                        }

                        // BARRA BOOKMARK & ZOOM RAPIDI
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Repeater {
                                model: ShellState.bookmarks
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 80
                                    implicitHeight: 36
                                    radius: 18
                                    clip: true
                                    color: bH.containsMouse ? Theme.primaryContainer : Theme.surfaceHigh
                                    scale: bH.pressed ? 0.94 : 1.0
                                    Behavior on scale { SpringAnimation { spring: 5.5; damping: 0.35 } }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 12
                                        x: 6
                                        horizontalAlignment: Text.AlignHCenter
                                        elide: Text.ElideRight
                                        text: `${modelData.icon} ${modelData.label}`
                                        color: bH.containsMouse ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface
                                        font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                    }
                                    MouseArea {
                                        id: bH; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { ShellState.jumpTo(modelData.x, modelData.y); ShellState.closeAll(); }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.preferredWidth: 92
                                implicitHeight: 36
                                radius: 18
                                clip: true
                                color: fitH.containsMouse ? Theme.tertiary : Theme.tertiaryContainer
                                Text {
                                    anchors.centerIn: parent
                                    text: "󰊓 " + I18n.s.fitAll
                                    color: fitH.containsMouse ? Theme.fgOnPrimary : Theme.fgOnTertiaryContainer
                                    font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                }
                                MouseArea {
                                    id: fitH; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: { Quickshell.execDetached(["driftwm", "msg", "action", "zoom-to-fit"]); ShellState.closeAll(); }
                                }
                            }
                        }

                        // UTILITY DOCK (3x2 senza overflow)
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 3
                            columnSpacing: 8
                            rowSpacing: 8

                            Repeater {
                                model: [
                                    { icon: "󰹑", label: I18n.s.actScreenshot,   cmd: ["sh", "-c", "sleep 0.25 && grim -g \"$(slurp)\" - | wl-copy && notify-send Screenshot 'Area copiata'"] },
                                    { icon: "󰗊", label: I18n.s.actOcr,  cmd: [ShellState.scriptsDir + "/ocr-screenshot.sh"] },
                                    { icon: "󰈊", label: I18n.s.actPicker, cmd: ["sh", "-c", "sleep 0.2 && hyprpicker -a"] },
                                    { icon: "󰅌", label: I18n.s.actClipboard,    cmd: [ShellState.scriptsDir + "/clipboard.sh"] },
                                    { icon: "󰖨", label: I18n.s.actShader,   cmd: [ShellState.scriptsDir + "/toggle-shader.sh"] },
                                    { icon: "󰌌", label: I18n.s.actKeybinds,     action: "cheatsheet" }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 140
                                    implicitHeight: 46
                                    radius: 16
                                    clip: true
                                    color: uH.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                                    scale: uH.pressed ? 0.94 : 1.0
                                    Behavior on color { ColorAnimation { duration: 150 } }
                                    Behavior on scale { SpringAnimation { spring: 5.5; damping: 0.35 } }

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 8

                                        Text {
                                            text: modelData.icon
                                            color: uH.containsMouse ? Theme.primary : Theme.fgOnSurfaceVariant
                                            font.family: Theme.font; font.pixelSize: 15
                                        }
                                        Text {
                                            text: modelData.label
                                            color: uH.containsMouse ? Theme.fgOnSecondaryContainer : Theme.fgOnSurface
                                            font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }

                                    MouseArea {
                                        id: uH; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (modelData.action === "cheatsheet") {
                                                ShellState.toggleCheatsheet();
                                            } else {
                                                ShellState.closeAll();
                                                Quickshell.execDetached(modelData.cmd);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
