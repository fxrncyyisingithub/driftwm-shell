import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: dashWin
        required property var modelData
        screen: modelData

        readonly property bool isTargetScreen: {
            if (ShellState.activeOutputName !== "") {
                return modelData.name === ShellState.activeOutputName;
            }
            return Quickshell.screens.length > 0 && modelData.name === Quickshell.screens[0].name;
        }
        readonly property bool activeHere: ShellState.dashboardOpen && isTargetScreen

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: activeHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: activeHere || card.prog > 0.01

        // --- Calendario ---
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

        // --- Meteo live (auto-IP via wttr.in) ---
        property string weatherTemp: "--\u00b0"
        property string weatherCond: ""
        property string weatherGlyph: "󰖐"

        function glyphForWeather(desc) {
            const s = (desc || "").toLowerCase();
            if (s.includes("thunder") || s.includes("storm")) return "󰖓";
            if (s.includes("snow") || s.includes("sleet") || s.includes("blizzard")) return "󰖘";
            if (s.includes("rain") || s.includes("drizzle") || s.includes("shower")) return "󰖗";
            if (s.includes("fog") || s.includes("mist") || s.includes("haze")) return "󰖑";
            if (s.includes("clear") || s.includes("sun")) return "󰖙";
            return "󰖐";
        }

        Process {
            id: weatherProc
            command: ["sh", "-c", "curl -fsS --max-time 4 'https://wttr.in/?format=%t|%C' 2>/dev/null || true"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const raw = text.trim();
                    if (!raw || !raw.includes("|")) return;
                    const parts = raw.split("|");
                    dashWin.weatherTemp = parts[0].trim().replace("+", "");
                    dashWin.weatherCond = (parts[1] || "").trim();
                    dashWin.weatherGlyph = dashWin.glyphForWeather(dashWin.weatherCond);
                }
            }
        }

        Timer {
            interval: 900000
            running: dashWin.isTargetScreen
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                weatherProc.running = false;
                weatherProc.running = true;
            }
        }

        // --- Media live tick ---
        property int mediaTick: 0
        Timer {
            interval: 1000
            running: dashWin.activeHere && ShellState.activePlayer !== null && ShellState.activePlayer.isPlaying
            repeat: true
            onTriggered: dashWin.mediaTick += 1
        }

        function fmtSec(sec) {
            if (!sec || sec < 0 || !isFinite(sec)) return "0:00";
            const total = Math.floor(sec);
            const m = Math.floor(total / 60);
            const s = total % 60;
            return m + ":" + (s < 10 ? "0" + s : String(s));
        }

        readonly property real mediaPos: {
            const _t = mediaTick;
            const p = ShellState.activePlayer;
            if (!p || !p.position) return 0;
            return p.position > 100000 ? p.position / 1000000.0 : p.position;
        }
        readonly property real mediaLen: {
            const p = ShellState.activePlayer;
            if (!p || !p.length) return 0;
            return p.length > 100000 ? p.length / 1000000.0 : p.length;
        }
        readonly property real mediaRatio: mediaLen > 0 ? Math.max(0.0, Math.min(1.0, mediaPos / mediaLen)) : 0.0

        // --- Scratchpad persistente ---
        readonly property string notesPath: Quickshell.env("HOME") + "/.config/quickshell/scratchpad.txt"
        property bool noteLoading: false

        FileView {
            id: notesFile
            path: dashWin.notesPath
            watchChanges: true
            printErrors: false
            onFileChanged: reload()
            onLoaded: {
                const incoming = text();
                if (incoming !== noteEdit.text) {
                    dashWin.noteLoading = true;
                    noteEdit.text = incoming;
                    dashWin.noteLoading = false;
                }
            }
        }

        Timer {
            id: noteSaveTimer
            interval: 450
            repeat: false
            onTriggered: {
                Quickshell.execDetached([
                    "python3", "-c",
                    "import sys, pathlib; pathlib.Path(sys.argv[1]).write_text(sys.argv[2], encoding='utf-8')",
                    dashWin.notesPath, noteEdit.text
                ]);
            }
        }

        Item {
            anchors.fill: parent
            focus: dashWin.activeHere
            Keys.onEscapePressed: ShellState.closeAll()

            Rectangle {
                anchors.fill: parent
                color: "#99000000"
                opacity: card.prog
                MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
            }

            Rectangle {
                id: card
                property real prog: dashWin.activeHere ? 1.0 : 0.0
                Behavior on prog { enabled: Config.animationsEnabled;
                    NumberAnimation {
                        duration: Config.animationsEnabled ? (dashWin.activeHere ? 280 : 170) : 1
                        easing.type: dashWin.activeHere ? Easing.OutExpo : Easing.InCubic
                    }
                }

                anchors.centerIn: parent
                width: Math.min(parent.width - 48, 1140)
                height: Math.min(parent.height - 64, 650)
                radius: Config.cardRadius
                color: Theme.surfaceLow
                border.width: 1
                border.color: Theme.outlineVariant
                opacity: prog
                scale: 0.93 + 0.07 * prog

                MouseArea { anchors.fill: parent }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 14

                    // === 1. HEADER BAR ===
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Rectangle {
                            implicitWidth: 46; implicitHeight: 46; radius: 23
                            color: Theme.primaryContainer
                            Text {
                                anchors.centerIn: parent
                                text: Config.logoGlyph
                                color: Theme.fgOnPrimaryContainer
                                font.family: Theme.font; font.pixelSize: 22
                            }
                        }

                        ColumnLayout {
                            spacing: 1; Layout.fillWidth: true
                            Text {
                                text: Config.customHost !== "" ? Config.customHost : `${Quickshell.env("USER") || "user"}@driftwm`
                                color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 15; font.bold: true
                            }
                            Text {
                                text: `Uptime ${ShellState.uptime}  \u00b7  ${I18n.locale.toString(ShellState.now, "dddd dd MMMM yyyy")}`
                                color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 11
                            }
                        }

                        // Weather Pill
                        Rectangle {
                            implicitWidth: wRow.implicitWidth + 22
                            implicitHeight: 34; radius: 17
                            color: wMa.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                            border.width: 1; border.color: Theme.outlineVariant
                            Row {
                                id: wRow
                                anchors.centerIn: parent
                                spacing: 7
                                Text {
                                    text: dashWin.weatherGlyph
                                    color: Theme.tertiary
                                    font.family: Theme.font; font.pixelSize: 15
                                }
                                Text {
                                    text: dashWin.weatherCond !== "" ? `${dashWin.weatherTemp}  \u00b7  ${dashWin.weatherCond}` : dashWin.weatherTemp
                                    color: Theme.fgOnSurface
                                    font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                    elide: Text.ElideRight
                                    width: Math.min(implicitWidth, 165)
                                }
                            }
                            MouseArea {
                                id: wMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: { weatherProc.running = false; weatherProc.running = true; }
                            }
                        }

                        // Theme Dots
                        Row {
                            spacing: 7
                            Repeater {
                                model: Theme.schemes
                                delegate: Rectangle {
                                    required property var modelData
                                    required property int index
                                    width: 26; height: 26; radius: 13
                                    color: modelData.primary
                                    border.width: Theme.schemeIndex === index ? 3 : 0
                                    border.color: Theme.fgOnSurface
                                    scale: thPick.pressed ? 0.85 : (Theme.schemeIndex === index ? 1.12 : 1.0)
                                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 6.0; damping: 0.38 } }
                                    MouseArea { id: thPick; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Theme.setScheme(index) }
                                }
                            }
                        }

                        // Language Pill
                        Rectangle {
                            implicitWidth: 44; implicitHeight: 34; radius: 17
                            color: langBtn.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                            border.width: 1; border.color: Theme.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: I18n.lang.toUpperCase()
                                color: langBtn.containsMouse ? Theme.fgOnSecondaryContainer : Theme.primary
                                font.family: Theme.font; font.pixelSize: 11; font.bold: true
                            }
                            MouseArea { id: langBtn; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: I18n.toggleLang() }
                        }

                        // Settings Gear
                        Rectangle {
                            implicitWidth: 34; implicitHeight: 34; radius: 17
                            color: setBtn.containsMouse ? Theme.primaryContainer : Theme.surfaceHigh
                            border.width: 1; border.color: Theme.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "󰒓"
                                color: setBtn.containsMouse ? Theme.fgOnPrimaryContainer : Theme.primary
                                font.family: Theme.font; font.pixelSize: 15
                            }
                            MouseArea { id: setBtn; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.toggleSettings() }
                        }

                        // Power Button
                        Rectangle {
                            implicitWidth: 36; implicitHeight: 36; radius: 18
                            color: dPwr.containsMouse ? Theme.errorContainer : Theme.surfaceHigh
                            Text { anchors.centerIn: parent; text: "󰐥"; color: dPwr.containsMouse ? Theme.fgOnErrorContainer : Theme.error; font.family: Theme.font; font.pixelSize: 16 }
                            MouseArea { id: dPwr; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.togglePower() }
                        }
                    }

                    // === 2. BENTO A 3 COLONNE ===
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 14

                        // --- COLONNA 1: Telemetria + Quick Controls + Media Pro ---
                        ColumnLayout {
                            Layout.preferredWidth: 325
                            Layout.minimumWidth: 300
                            Layout.maximumWidth: 340
                            Layout.fillHeight: true
                            spacing: 12

                            // TELEMETRIA SISTEMA
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 158
                                radius: 22
                                color: Theme.surfaceContainer

                                ColumnLayout {
                                    anchors.fill: parent; anchors.margins: 14; spacing: 9

                                    Text { text: "󰍛  " + I18n.s.telemetry; color: Theme.primary; font.family: Theme.font; font.pixelSize: 10; font.bold: true }

                                    RowLayout {
                                        Layout.fillWidth: true; spacing: 8
                                        Text { text: "CPU"; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10; Layout.preferredWidth: 30 }
                                        Rectangle {
                                            Layout.fillWidth: true; height: 9; radius: 4.5; color: Theme.surfaceMax
                                            Rectangle {
                                                width: parent.width * (ShellState.cpuPct / 100.0); height: parent.height; radius: 4.5; color: Theme.primary
                                                Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(350); easing.type: Easing.OutCubic } }
                                            }
                                        }
                                        Text { text: `${ShellState.cpuPct}%`; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 68; horizontalAlignment: Text.AlignRight }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true; spacing: 8
                                        Text { text: "RAM"; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10; Layout.preferredWidth: 30 }
                                        Rectangle {
                                            Layout.fillWidth: true; height: 9; radius: 4.5; color: Theme.surfaceMax
                                            Rectangle {
                                                width: parent.width * (ShellState.ramPct / 100.0); height: parent.height; radius: 4.5; color: Theme.secondary
                                                Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(350); easing.type: Easing.OutCubic } }
                                            }
                                        }
                                        Text { text: ShellState.ramTxt; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 68; horizontalAlignment: Text.AlignRight }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true; spacing: 8
                                        Text { text: "GPU"; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10; Layout.preferredWidth: 30 }
                                        Rectangle {
                                            Layout.fillWidth: true; height: 9; radius: 4.5; color: Theme.surfaceMax
                                            Rectangle {
                                                width: parent.width * (ShellState.gpuLoad / 100.0); height: parent.height; radius: 4.5; color: Theme.tertiary
                                                Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(350); easing.type: Easing.OutCubic } }
                                            }
                                        }
                                        Text { text: `${ShellState.gpuLoad}% ${ShellState.gpuTemp}\u00b0`; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 68; horizontalAlignment: Text.AlignRight }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text { text: `󰋊 ${I18n.s.disk} / ${ShellState.diskPct}%`; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10; Layout.fillWidth: true }
                                        Text { text: `VRAM ${ShellState.gpuVram}`; color: Theme.tertiary; font.family: Theme.font; font.pixelSize: 10; font.bold: true }
                                    }
                                }
                            }

                            // QUICK CONTROLS (Volume Slider + Pillole Toggle)
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 112
                                radius: 22
                                color: Theme.surfaceContainer

                                ColumnLayout {
                                    anchors.fill: parent; anchors.margins: 14; spacing: 10

                                    // Volume Slider
                                    RowLayout {
                                        Layout.fillWidth: true; spacing: 10
                                        Rectangle {
                                            implicitWidth: 30; implicitHeight: 30; radius: 15
                                            color: ShellState.isMuted ? Theme.errorContainer : Theme.surfaceHigh
                                            Text {
                                                anchors.centerIn: parent
                                                text: ShellState.isMuted ? "󰖁" : "󰕾"
                                                color: ShellState.isMuted ? Theme.fgOnErrorContainer : Theme.primary
                                                font.family: Theme.font; font.pixelSize: 14
                                            }
                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
                                            }
                                        }

                                        Item {
                                            id: volTrack
                                            Layout.fillWidth: true
                                            implicitHeight: 22

                                            Rectangle {
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: parent.width; height: 10; radius: 5
                                                color: Theme.surfaceMax
                                                Rectangle {
                                                    width: parent.width * Math.max(0, Math.min(1, ShellState.volPct / 100.0))
                                                    height: parent.height; radius: 5
                                                    color: ShellState.isMuted ? Theme.outline : Theme.primary
                                                    Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(100) } }
                                                }
                                            }

                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                function setFromX(mx) {
                                                    const pct = Math.max(0, Math.min(100, Math.round((mx / volTrack.width) * 100)));
                                                    Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", pct + "%"]);
                                                }
                                                onPressed: (m) => setFromX(m.x)
                                                onPositionChanged: (m) => { if (pressed) setFromX(m.x); }
                                            }
                                        }

                                        Text {
                                            text: ShellState.isMuted ? I18n.s.muteShort : `${ShellState.volPct}%`
                                            color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                            Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight
                                        }
                                    }

                                    // 3 Pillole Quick Toggles
                                    RowLayout {
                                        Layout.fillWidth: true; spacing: 8

                                        Rectangle {
                                            Layout.fillWidth: true; implicitHeight: 36; radius: 14
                                            color: ShellState.wifiEnabled ? Theme.primaryContainer : Theme.surfaceHigh
                                            Text {
                                                anchors.centerIn: parent
                                                text: (ShellState.wifiEnabled ? "󰖩 " : "󰖪 ") + "Wi-Fi"
                                                color: ShellState.wifiEnabled ? Theme.fgOnPrimaryContainer : Theme.fgOnSurfaceVariant
                                                font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                            }
                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: Quickshell.execDetached(["nmcli", "radio", "wifi", ShellState.wifiEnabled ? "off" : "on"])
                                            }
                                        }

                                        Rectangle {
                                            Layout.fillWidth: true; implicitHeight: 36; radius: 14
                                            color: ShellState.dndEnabled ? Theme.tertiaryContainer : Theme.surfaceHigh
                                            Text {
                                                anchors.centerIn: parent
                                                text: (ShellState.dndEnabled ? "󰂛 " : "󰂚 ") + "DND"
                                                color: ShellState.dndEnabled ? Theme.fgOnTertiaryContainer : Theme.fgOnSurfaceVariant
                                                font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                            }
                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: ShellState.toggleDnd()
                                            }
                                        }

                                        Rectangle {
                                            Layout.fillWidth: true; implicitHeight: 36; radius: 14
                                            color: ecoMa.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                                            Text {
                                                anchors.centerIn: parent
                                                text: "󰖨 Eco"
                                                color: ecoMa.containsMouse ? Theme.fgOnSecondaryContainer : Theme.fgOnSurface
                                                font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                            }
                                            MouseArea {
                                                id: ecoMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                                onClicked: { Config.shaderEco = !Config.shaderEco; Config.save(); ShaderService.scheduleApply(); }
                                            }
                                        }
                                    }
                                }
                            }

                            // MEDIA PLAYER PRO (Caelestia/Noctalia style con progress bar)
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 22
                                color: Theme.tertiaryContainer
                                clip: true

                                ColumnLayout {
                                    anchors.fill: parent; anchors.margins: 14; spacing: 10

                                    RowLayout {
                                        Layout.fillWidth: true; spacing: 12

                                        Rectangle {
                                            implicitWidth: 68; implicitHeight: 68; radius: 16
                                            color: Theme.tertiary; clip: true
                                            Image {
                                                id: dArt; anchors.fill: parent; fillMode: Image.PreserveAspectCrop
                                                source: ShellState.activePlayer ? ShellState.activePlayer.trackArtUrl : ""
                                            }
                                            Text { visible: dArt.status !== Image.Ready; anchors.centerIn: parent; text: "󰎈"; color: Theme.fgOnPrimary; font.family: Theme.font; font.pixelSize: 26 }
                                        }

                                        ColumnLayout {
                                            spacing: 3; Layout.fillWidth: true

                                            Rectangle {
                                                visible: ShellState.activePlayer !== null
                                                implicitWidth: plIdTxt.implicitWidth + 12; implicitHeight: 18; radius: 9
                                                color: Theme.surfaceLow
                                                Text {
                                                    id: plIdTxt; anchors.centerIn: parent
                                                    text: ShellState.activePlayer ? (ShellState.activePlayer.identity || "MPRIS") : ""
                                                    color: Theme.tertiary; font.family: Theme.font; font.pixelSize: 9; font.bold: true
                                                }
                                            }

                                            Text {
                                                text: ShellState.activePlayer && ShellState.activePlayer.trackTitle ? ShellState.activePlayer.trackTitle : I18n.s.noPlayback
                                                color: Theme.fgOnTertiaryContainer; font.family: Theme.font; font.pixelSize: 12; font.bold: true
                                                elide: Text.ElideRight; Layout.fillWidth: true
                                            }

                                            Text {
                                                text: ShellState.activePlayer ? (ShellState.activePlayer.trackArtist || ShellState.activePlayer.identity) : I18n.s.startMediaHint
                                                color: Theme.tertiary; font.family: Theme.font; font.pixelSize: 10
                                                elide: Text.ElideRight; Layout.fillWidth: true
                                            }
                                        }
                                    }

                                    // Progress bar + tempi
                                    ColumnLayout {
                                        Layout.fillWidth: true; spacing: 4
                                        Rectangle {
                                            Layout.fillWidth: true; height: 6; radius: 3
                                            color: Theme.surfaceLow
                                            Rectangle {
                                                width: parent.width * dashWin.mediaRatio
                                                height: parent.height; radius: 3
                                                color: Theme.tertiary
                                                Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(250) } }
                                            }
                                        }
                                        RowLayout {
                                            Layout.fillWidth: true
                                            Text { text: dashWin.fmtSec(dashWin.mediaPos); color: Theme.fgOnTertiaryContainer; opacity: 0.8; font.family: Theme.font; font.pixelSize: 9 }
                                            Item { Layout.fillWidth: true }
                                            Text { text: dashWin.fmtSec(dashWin.mediaLen); color: Theme.fgOnTertiaryContainer; opacity: 0.8; font.family: Theme.font; font.pixelSize: 9 }
                                        }
                                    }

                                    // Cava Audio Visualizer (0% CPU when paused)
                                    Row {
                                        visible: CavaService.active
                                        Layout.alignment: Qt.AlignHCenter
                                        spacing: 4
                                        height: 22

                                        Repeater {
                                            model: CavaService.bars
                                            delegate: Rectangle {
                                                required property real modelData
                                                anchors.bottom: parent.bottom
                                                width: 6
                                                height: Math.max(4, Math.min(22, (modelData / 100.0) * 22))
                                                radius: 3
                                                color: Theme.tertiary
                                                opacity: 0.88
                                                Behavior on height { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(70) } }
                                            }
                                        }
                                    }

                                    Item { Layout.fillHeight: true }

                                    // Controlli centrati
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Item { Layout.fillWidth: true }
                                        Rectangle {
                                            implicitWidth: 36; implicitHeight: 36; radius: 18
                                            color: Theme.surfaceLow
                                            Text { anchors.centerIn: parent; text: "󰒮"; color: Theme.fgOnTertiaryContainer; font.family: Theme.font; font.pixelSize: 16 }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoPrevious) ShellState.activePlayer.previous() }
                                        }
                                        Rectangle {
                                            implicitWidth: 46; implicitHeight: 36; radius: 18
                                            color: Theme.tertiary
                                            Text {
                                                anchors.centerIn: parent
                                                text: (ShellState.activePlayer && ShellState.activePlayer.isPlaying) ? "󰏤" : "󰐊"
                                                color: Theme.fgOnPrimary; font.family: Theme.font; font.pixelSize: 18
                                            }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canTogglePlaying) ShellState.activePlayer.togglePlaying() }
                                        }
                                        Rectangle {
                                            implicitWidth: 36; implicitHeight: 36; radius: 18
                                            color: Theme.surfaceLow
                                            Text { anchors.centerIn: parent; text: "󰒭"; color: Theme.fgOnTertiaryContainer; font.family: Theme.font; font.pixelSize: 16 }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoNext) ShellState.activePlayer.next() }
                                        }
                                        Item { Layout.fillWidth: true }
                                    }
                                }
                            }
                        }

                        // --- COLONNA 2 (CENTRALE): Minimappa 2D + Bookmarks + Utility Dock ---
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
                                        Layout.preferredWidth: 74
                                        implicitHeight: 36; radius: 18; clip: true
                                        color: bH.containsMouse ? Theme.primaryContainer : Theme.surfaceHigh
                                        scale: bH.pressed ? 0.94 : 1.0
                                        Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.35 } }

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: parent.width - 10; x: 5
                                            horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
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
                                    Layout.preferredWidth: 88
                                    implicitHeight: 36; radius: 18; clip: true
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

                            // UTILITY DOCK 3x2
                            GridLayout {
                                Layout.fillWidth: true
                                columns: 3
                                columnSpacing: 8
                                rowSpacing: 8

                                Repeater {
                                    model: [
                                        { icon: "󰹑", label: I18n.s.actScreenshot, cmd: ["sh", "-c", "sleep 0.25 && grim -g \"$(slurp)\" - | wl-copy && notify-send Screenshot 'Area copiata'"] },
                                        { icon: "󰗊", label: I18n.s.actOcr,        cmd: [ShellState.scriptsDir + "/ocr-screenshot.sh"] },
                                        { icon: "󰈊", label: I18n.s.actPicker,     cmd: ["sh", "-c", "sleep 0.2 && hyprpicker -a"] },
                                        { icon: "󰅌", label: I18n.s.actClipboard,  cmd: [ShellState.scriptsDir + "/clipboard.sh"] },
                                        { icon: "󰖨", label: I18n.s.actShader,     cmd: [ShellState.scriptsDir + "/toggle-shader.sh"] },
                                        { icon: "󰌌", label: I18n.s.actKeybinds,   action: "cheatsheet" }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 120
                                        implicitHeight: 46; radius: 16; clip: true
                                        color: uH.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                                        scale: uH.pressed ? 0.94 : 1.0
                                        Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(150) } }
                                        Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.35 } }

                                        RowLayout {
                                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 7
                                            Text {
                                                text: modelData.icon
                                                color: uH.containsMouse ? Theme.primary : Theme.fgOnSurfaceVariant
                                                font.family: Theme.font; font.pixelSize: 15
                                            }
                                            Text {
                                                text: modelData.label
                                                color: uH.containsMouse ? Theme.fgOnSecondaryContainer : Theme.fgOnSurface
                                                font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                                elide: Text.ElideRight; Layout.fillWidth: true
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

                        // --- COLONNA 3 (DESTRA): Calendario + Scratchpad Persistente ---
                        ColumnLayout {
                            Layout.preferredWidth: 280
                            Layout.minimumWidth: 260
                            Layout.maximumWidth: 300
                            Layout.fillHeight: true
                            spacing: 12

                            // CALENDARIO INTERATTIVO
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 224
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
                                            text: "\u2022"; color: Theme.primary; font.family: Theme.font; font.pixelSize: 12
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
                                                Layout.fillWidth: true; implicitHeight: 22; radius: 11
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

                            // SCRATCHPAD / NOTE RAPIDE (End-4 / Ax-Shell style)
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 22
                                color: Theme.surfaceContainer

                                ColumnLayout {
                                    anchors.fill: parent; anchors.margins: 14; spacing: 8

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text {
                                            text: "󰏫  " + (I18n.lang === "it" ? "NOTE RAPIDE" : "SCRATCHPAD")
                                            color: Theme.primary; font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                            Layout.fillWidth: true
                                        }
                                        Rectangle {
                                            implicitWidth: 24; implicitHeight: 24; radius: 12
                                            color: clrNote.containsMouse ? Theme.errorContainer : Theme.surfaceHigh
                                            Text {
                                                anchors.centerIn: parent; text: "󰆴"
                                                color: clrNote.containsMouse ? Theme.fgOnErrorContainer : Theme.fgOnSurfaceVariant
                                                font.family: Theme.font; font.pixelSize: 12
                                            }
                                            MouseArea {
                                                id: clrNote; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                                onClicked: { noteEdit.text = ""; noteSaveTimer.restart(); }
                                            }
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        radius: 14
                                        color: Theme.surfaceHigh
                                        border.width: noteEdit.activeFocus ? 1.5 : 1
                                        border.color: noteEdit.activeFocus ? Theme.primary : Theme.outlineVariant
                                        clip: true

                                        Text {
                                            visible: noteEdit.text === ""
                                            anchors.top: parent.top; anchors.left: parent.left; anchors.margins: 10
                                            text: I18n.lang === "it" ? "Scrivi appunti, TODO o comandi..." : "Jot down notes, TODOs, commands..."
                                            color: Theme.fgOnSurfaceVariant; opacity: 0.9
                                            font.family: Theme.font; font.pixelSize: 11
                                        }

                                        Flickable {
                                            id: noteFlick
                                            anchors.fill: parent; anchors.margins: 10
                                            contentWidth: width
                                            contentHeight: Math.max(height, noteEdit.implicitHeight)
                                            clip: true

                                            TextEdit {
                                                id: noteEdit
                                                width: noteFlick.width
                                                wrapMode: TextEdit.Wrap
                                                selectByMouse: true
                                                color: Theme.fgOnSurface
                                                selectionColor: Theme.primaryContainer
                                                selectedTextColor: Theme.fgOnPrimaryContainer
                                                font.family: Theme.font; font.pixelSize: 11
                                                onTextChanged: {
                                                    if (!dashWin.noteLoading) noteSaveTimer.restart();
                                                }
                                                Keys.onEscapePressed: ShellState.closeAll()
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
