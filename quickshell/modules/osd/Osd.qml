import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: osdWin
        required property var modelData
        screen: modelData

        readonly property bool activeHere: ShellState.osdVisible && ShellState.isFocusedScreen(modelData)
        readonly property string mode: ShellState.osdMode

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { bottom: true }
        margins.bottom: 34
        implicitWidth: 310
        implicitHeight: 64
        color: "transparent"
        visible: activeHere || osdPill.prog > 0.01

        Rectangle {
            id: osdPill
            property real prog: osdWin.activeHere ? 1.0 : 0.0
            Behavior on prog { enabled: Config.animationsEnabled;
                NumberAnimation {
                    duration: osdWin.activeHere ? Motion.medium1 : Motion.short3
                    easing.type: osdWin.activeHere ? Motion.overshoot : Motion.standardIn
                }
            }

            anchors.horizontalCenter: parent.horizontalCenter
            y: (1.0 - prog) * 18
            width: osdWin.mode === "layout" ? 210 : 292
            height: 54
            radius: Theme.shapeXLIncreased
            color: Theme.surfaceLow
            border.width: 1
            border.color: Theme.outlineVariant
            opacity: prog

            Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short3; easing.type: Motion.standard } }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 12

                Text {
                    text: {
                        if (osdWin.mode === "zoom") return "󰍉";
                        if (osdWin.mode === "layout") return "󰌌";
                        return ShellState.isMuted ? "󰖁" : (ShellState.volPct < 35 ? "󰕿" : (ShellState.volPct < 70 ? "󰖀" : "󰕾"));
                    }
                    color: {
                        if (osdWin.mode === "zoom") return Theme.tertiary;
                        if (osdWin.mode === "layout") return Theme.secondary;
                        return ShellState.isMuted ? Theme.error : Theme.primary;
                    }
                    font.family: Theme.mono
                    font.pixelSize: 18
                }

                // Barra progresso (Volume o Zoom)
                Rectangle {
                    visible: osdWin.mode !== "layout"
                    Layout.fillWidth: true
                    height: 10
                    radius: 5
                    color: Theme.surfaceMax

                    Rectangle {
                        width: {
                            if (osdWin.mode === "zoom") {
                                return Math.max(0, Math.min(parent.width, parent.width * ((ShellState.zoomPct - 20) / 230.0)));
                            }
                            return Math.min(parent.width, parent.width * (ShellState.volPct / 150.0));
                        }
                        height: parent.height
                        radius: 5
                        color: {
                            if (osdWin.mode === "zoom") return Theme.tertiary;
                            return ShellState.isMuted ? Theme.error : (ShellState.volPct > 100 ? Theme.tertiary : Theme.primary);
                        }
                        Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short2; easing.type: Motion.standard } }
                    }
                }

                // Testo layout tastiera (quando mode === "layout")
                Text {
                    visible: osdWin.mode === "layout"
                    Layout.fillWidth: true
                    text: (ShellState.kbLayout || "US").toUpperCase()
                    color: Theme.fgOnSurface
                    font.family: Theme.mono
                    font.pixelSize: 14
                    font.bold: true
                    horizontalAlignment: Text.AlignCenter
                }

                // Valore numerico (Volume o Zoom)
                Text {
                    visible: osdWin.mode !== "layout"
                    text: {
                        if (osdWin.mode === "zoom") return `${ShellState.zoomPct}%`;
                        return ShellState.isMuted ? I18n.s.muteShort : `${ShellState.volPct}%`;
                    }
                    color: (osdWin.mode === "volume" && ShellState.isMuted) ? Theme.error : Theme.fgOnSurface
                    font.family: Theme.mono
                    font.pixelSize: Theme.type.labelMedium.size
                    font.bold: true
                    Layout.preferredWidth: 46
                    horizontalAlignment: Text.AlignRight
                }
            }
        }
    }
}
