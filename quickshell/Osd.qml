import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "."

PanelWindow {
    id: osdWin
    screen: ShellState.focusedScreen

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { bottom: true }
    margins.bottom: 34
    implicitWidth: 270
    implicitHeight: 62
    color: "transparent"
    visible: ShellState.osdVisible || osdPill.prog > 0.01

    Rectangle {
        id: osdPill
        property real prog: ShellState.osdVisible ? 1.0 : 0.0
        Behavior on prog { NumberAnimation { duration: ShellState.osdVisible ? 220 : 180; easing.type: ShellState.osdVisible ? Easing.OutBack : Easing.InCubic } }

        anchors.horizontalCenter: parent.horizontalCenter
        y: (1.0 - prog) * 18
        width: 260; height: 52; radius: 26
        color: Theme.surfaceLow
        border.width: 1; border.color: Theme.outlineVariant
        opacity: prog

        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 12

            Text {
                text: ShellState.isMuted ? "󰖁" : (ShellState.volPct < 35 ? "󰕿" : (ShellState.volPct < 70 ? "󰖀" : "󰕾"))
                color: ShellState.isMuted ? Theme.error : Theme.primary
                font.family: Theme.font; font.pixelSize: 18
            }

            Rectangle {
                Layout.fillWidth: true; height: 10; radius: 5; color: Theme.surfaceMax
                Rectangle {
                    width: Math.min(parent.width, parent.width * (ShellState.volPct / 150.0))
                    height: parent.height; radius: 5
                    color: ShellState.isMuted ? Theme.error : (ShellState.volPct > 100 ? Theme.tertiary : Theme.primary)
                    Behavior on width { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
                }
            }

            Text {
                text: ShellState.isMuted ? "MUTE" : `${ShellState.volPct}%`
                color: ShellState.isMuted ? Theme.error : Theme.fgOnSurface
                font.family: Theme.font; font.pixelSize: 11; font.bold: true
                Layout.preferredWidth: 38; horizontalAlignment: Text.AlignRight
            }
        }
    }
}
