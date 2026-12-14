import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: launcherWin
        required property var modelData
        screen: modelData

        readonly property bool isTargetScreen: {
            if (ShellState.activeOutputName !== "") {
                return modelData.name === ShellState.activeOutputName;
            }
            return Quickshell.screens.length > 0 && modelData.name === Quickshell.screens[0].name;
        }
        readonly property bool activeHere: ShellState.launcherOpen && isTargetScreen

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: activeHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: activeHere || card.prog > 0.01

        property int selectedIndex: 0
        property string queryText: ""

        readonly property string modeTag: {
            const q = queryText.trim();
            if (q.startsWith("=")) return "CALC";
            if (q.startsWith(">")) return "EXEC";
            if (q.startsWith("@")) return "CANVAS";
            return "APPS";
        }

        readonly property var results: {
            if (!visible) return [];
            const raw = queryText.trim();

            if (raw.startsWith("=")) {
                const expr = raw.slice(1).trim().replace(/\^/g, "**");
                let out = I18n.s.calcPrompt;
                let valid = false;
                if (expr !== "" && /^[0-9+\-*/().%\s*]+$/.test(expr)) {
                    try {
                        const val = Function('"use strict";return (' + expr + ')')();
                        if (typeof val === "number" && isFinite(val)) {
                            out = String(Math.round(val * 1000000) / 1000000);
                            valid = true;
                        }
                    } catch (e) {}
                }
                return [{
                    kind: "calc",
                    title: out,
                    subtitle: valid ? I18n.s.calcCopyHint : I18n.s.calcExample,
                    glyph: "󰃬",
                    iconName: "",
                    valid: valid,
                    entry: null
                }];
            }

            if (raw.startsWith(">")) {
                const cmd = raw.slice(1).trim();
                return [{
                    kind: "cmd",
                    title: cmd !== "" ? cmd : I18n.s.cmdPrompt,
                    subtitle: I18n.s.cmdHint,
                    glyph: "",
                    iconName: "",
                    cmd: cmd,
                    entry: null
                }];
            }

            if (raw.startsWith("@")) {
                const q = raw.slice(1).trim().toLowerCase();
                const out = [];
                for (let i = 0; i < ShellState.bookmarks.length; i++) {
                    const b = ShellState.bookmarks[i];
                    if (q === "" || b.label.toLowerCase().includes(q) || b.key.includes(q)) {
                        out.push({
                            kind: "bookmark",
                            title: `${I18n.s.zonePrefix} ${b.key} · ${b.label}`,
                            subtitle: `${I18n.s.teleportSub} [${b.x}, ${b.y}]`,
                            glyph: b.icon,
                            iconName: "",
                            x: b.x,
                            y: b.y,
                            entry: null
                        });
                    }
                }
                for (let j = 0; j < ShellState.canvasWindows.length; j++) {
                    const w = ShellState.canvasWindows[j];
                    if (q === "" || w.appId.toLowerCase().includes(q) || w.title.toLowerCase().includes(q)) {
                        out.push({
                            kind: "window",
                            title: w.appId,
                            subtitle: w.title || `${I18n.s.windowSub} #${w.id}`,
                            glyph: ShellState.glyphForApp(w.appId),
                            iconName: w.appId,
                            winId: w.id,
                            entry: null
                        });
                    }
                }
                return out;
            }

            const q = raw.toLowerCase();
            const apps = DesktopEntries.applications.values;
            const scored = [];
            for (let i = 0; i < apps.length; i++) {
                const app = apps[i];
                if (!app || app.noDisplay) continue;
                const name = (app.name || "").toLowerCase();
                const gen = (app.genericName || "").toLowerCase();
                const comm = (app.comment || "").toLowerCase();
                const id = (app.id || "").toLowerCase();

                let score = 0;
                if (q === "") score = 10;
                else if (name.startsWith(q)) score = 100;
                else if (name.includes(" " + q)) score = 80;
                else if (name.includes(q)) score = 60;
                else if (id.includes(q) || gen.includes(q)) score = 40;
                else if (comm.includes(q)) score = 20;

                if (score > 0) {
                    scored.push({
                        score: score,
                        kind: "app",
                        title: app.name || app.id,
                        subtitle: app.genericName || app.comment || app.id || "",
                        glyph: ShellState.glyphForApp(app.id || app.name),
                        iconName: app.icon || app.id || "",
                        entry: app
                    });
                }
            }

            scored.sort((a, b) => (b.score !== a.score) ? (b.score - a.score) : a.title.localeCompare(b.title));
            return scored.slice(0, 40);
        }

        onResultsChanged: {
            if (selectedIndex >= results.length) selectedIndex = Math.max(0, results.length - 1);
        }

        onActiveHereChanged: {
            if (activeHere) {
                queryText = "";
                searchInput.text = "";
                selectedIndex = 0;
                searchInput.forceActiveFocus();
            }
        }

        function activateCurrent() {
            if (results.length === 0) return;
            const item = results[Math.max(0, Math.min(selectedIndex, results.length - 1))];
            if (!item) return;

            if (item.kind === "app" && item.entry) {
                ShellState.closeAll();
                item.entry.execute();
            } else if (item.kind === "calc" && item.valid) {
                ShellState.closeAll();
                Quickshell.execDetached(["wl-copy", item.title]);
            } else if (item.kind === "cmd" && item.cmd !== "") {
                ShellState.closeAll();
                Quickshell.execDetached(["sh", "-c", item.cmd]);
            } else if (item.kind === "bookmark") {
                ShellState.jumpTo(item.x, item.y);
                ShellState.closeAll();
            } else if (item.kind === "window") {
                ShellState.focusWindowId(item.winId);
                ShellState.closeAll();
            }
        }

        Item {
            anchors.fill: parent

            Rectangle {
                anchors.fill: parent
                color: "#99000000"
                opacity: card.prog
                MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
            }

            Rectangle {
                id: card
                property real prog: launcherWin.activeHere ? 1.0 : 0.0
                Behavior on prog { enabled: Config.animationsEnabled;
                    NumberAnimation {
                        duration: Config.animationsEnabled ? (launcherWin.activeHere ? 260 : 160) : 1
                        easing.type: launcherWin.activeHere ? Easing.OutExpo : Easing.InCubic
                    }
                }

                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.round(parent.height * 0.16) + (1.0 - prog) * -22
                width: Math.min(parent.width - 64, Config.launcherWidth)
                height: Math.min(parent.height * 0.68, 108 + Math.max(1, Math.min(Config.launcherMaxRows, launcherWin.results.length)) * 54)
                radius: Config.cardRadius
                color: Theme.surfaceLow
                border.width: 1
                border.color: Theme.outlineVariant
                opacity: prog
                scale: 0.92 + 0.08 * prog

                Behavior on height { enabled: Config.animationsEnabled; NumberAnimation { duration: Config.animationsEnabled ? 200 : 1; easing.type: Easing.OutExpo } }

                MouseArea { anchors.fill: parent }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 50
                        radius: 25
                        color: Theme.surfaceHigh
                        border.width: searchInput.activeFocus ? 1.5 : 1
                        border.color: searchInput.activeFocus ? Theme.primary : Theme.outlineVariant

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 12
                            spacing: 10

                            Text {
                                text: launcherWin.modeTag === "CALC" ? "󰃬" : (launcherWin.modeTag === "EXEC" ? "" : (launcherWin.modeTag === "CANVAS" ? "󰆾" : "󰍉"))
                                color: Theme.primary
                                font.family: Theme.font
                                font.pixelSize: 17
                            }

                            Item {
                                Layout.fillWidth: true
                                implicitHeight: 26

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: searchInput.text === ""
                                    text: I18n.s.searchPlaceholder
                                    color: Theme.fgOnSurfaceVariant
                                    opacity: 0.65
                                    font.family: Theme.font
                                    font.pixelSize: 12
                                }

                                TextInput {
                                    id: searchInput
                                    anchors.fill: parent
                                    verticalAlignment: TextInput.AlignVCenter
                                    color: Theme.fgOnSurface
                                    selectionColor: Theme.primaryContainer
                                    selectedTextColor: Theme.fgOnPrimaryContainer
                                    font.family: Theme.font
                                    font.pixelSize: 13
                                    font.bold: true
                                    clip: true

                                    onTextChanged: {
                                        launcherWin.queryText = text;
                                        launcherWin.selectedIndex = 0;
                                    }

                                    Keys.onPressed: (ev) => {
                                        const len = launcherWin.results.length;
                                        if (ev.key === Qt.Key_Escape) {
                                            if (text !== "") text = "";
                                            else ShellState.closeAll();
                                            ev.accepted = true;
                                        } else if (ev.key === Qt.Key_Down || ev.key === Qt.Key_Tab || (ev.key === Qt.Key_N && (ev.modifiers & Qt.ControlModifier))) {
                                            if (len > 0) launcherWin.selectedIndex = (launcherWin.selectedIndex + 1) % len;
                                            ev.accepted = true;
                                        } else if (ev.key === Qt.Key_Up || ev.key === Qt.Key_Backtab || (ev.key === Qt.Key_P && (ev.modifiers & Qt.ControlModifier))) {
                                            if (len > 0) launcherWin.selectedIndex = (launcherWin.selectedIndex - 1 + len) % len;
                                            ev.accepted = true;
                                        } else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) {
                                            launcherWin.activateCurrent();
                                            ev.accepted = true;
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                implicitWidth: badgeTxt.implicitWidth + 14
                                implicitHeight: 24
                                radius: 12
                                color: launcherWin.modeTag === "APPS" ? Theme.surfaceMax : Theme.primaryContainer
                                Text {
                                    id: badgeTxt
                                    anchors.centerIn: parent
                                    text: launcherWin.modeTag === "APPS" ? `${launcherWin.results.length}` : launcherWin.modeTag
                                    color: launcherWin.modeTag === "APPS" ? Theme.fgOnSurfaceVariant : Theme.fgOnPrimaryContainer
                                    font.family: Theme.font
                                    font.pixelSize: 10
                                    font.bold: true
                                }
                            }
                        }
                    }

                    ListView {
                        id: appList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 4
                        currentIndex: launcherWin.selectedIndex
                        model: launcherWin.results

                        onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

                        highlightFollowsCurrentItem: true
                        highlightMoveDuration: Config.animationsEnabled ? 170 : 1
                        highlightResizeDuration: Config.animationsEnabled ? 170 : 1
                        highlight: Rectangle { radius: 18; color: Theme.secondaryContainer }

                        delegate: Item {
                            required property var modelData
                            required property int index
                            property bool isSel: index === launcherWin.selectedIndex

                            width: appList.width
                            height: 50

                            Rectangle {
                                anchors.fill: parent
                                radius: 18
                                color: (!parent.isSel && rowHover.containsMouse) ? Theme.surfaceHigh : "transparent"
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 14
                                spacing: 12

                                Rectangle {
                                    implicitWidth: 36; implicitHeight: 36
                                    radius: parent.parent.isSel ? 18 : 12
                                    color: parent.parent.isSel ? Theme.primaryContainer : Theme.surfaceHigh
                                    Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Config.animationsEnabled ? 160 : 1; easing.type: Easing.OutBack } }

                                    property string resolvedIcon: modelData.iconName !== "" ? Quickshell.iconPath(modelData.iconName, true) : ""

                                    Image {
                                        id: appIco
                                        visible: parent.resolvedIcon !== "" && status === Image.Ready
                                        anchors.centerIn: parent
                                        width: 20; height: 20
                                        sourceSize: Qt.size(24, 24)
                                        source: parent.resolvedIcon
                                    }

                                    Text {
                                        visible: !appIco.visible
                                        anchors.centerIn: parent
                                        text: modelData.glyph
                                        color: parent.parent.parent.isSel ? Theme.fgOnPrimaryContainer : Theme.primary
                                        font.family: Theme.font
                                        font.pixelSize: 16
                                    }
                                }

                                ColumnLayout {
                                    spacing: 1
                                    Layout.fillWidth: true
                                    Text {
                                        text: modelData.title
                                        color: parent.parent.parent.isSel ? Theme.fgOnSecondaryContainer : Theme.fgOnSurface
                                        font.family: Theme.font; font.pixelSize: 12; font.bold: true
                                        elide: Text.ElideRight; Layout.fillWidth: true
                                    }
                                    Text {
                                        visible: Config.launcherShowSubtitles && modelData.subtitle !== ""
                                        text: modelData.subtitle
                                        color: parent.parent.parent.isSel ? Theme.secondary : Theme.fgOnSurfaceVariant
                                        font.family: Theme.font; font.pixelSize: 10
                                        elide: Text.ElideRight; Layout.fillWidth: true
                                    }
                                }

                                Text {
                                    visible: parent.parent.isSel
                                    text: "󰌑"
                                    color: Theme.primary
                                    font.family: Theme.font
                                    font.pixelSize: 14
                                }
                            }

                            MouseArea {
                                id: rowHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: launcherWin.selectedIndex = index
                                onClicked: {
                                    launcherWin.selectedIndex = index;
                                    launcherWin.activateCurrent();
                                }
                            }
                        }

                        Text {
                            visible: launcherWin.results.length === 0
                            anchors.centerIn: parent
                            text: I18n.s.noResults
                            color: Theme.fgOnSurfaceVariant
                            font.family: Theme.font
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }
}
