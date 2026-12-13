import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "."

PanelWindow {
    id: mmWin
    screen: ShellState.focusedScreen

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: ShellState.minimapOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: ShellState.minimapOpen || mmCard.prog > 0.01

    Item {
        anchors.fill: parent
        focus: ShellState.minimapOpen
        Keys.onEscapePressed: ShellState.closeAll()

        Rectangle {
            anchors.fill: parent; color: "#88000000"; opacity: mmCard.prog
            MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
        }

        Rectangle {
            id: mmCard
            property real prog: ShellState.minimapOpen ? 1.0 : 0.0
            Behavior on prog { NumberAnimation { duration: ShellState.minimapOpen ? 260 : 160; easing.type: ShellState.minimapOpen ? Easing.OutExpo : Easing.InCubic } }

            anchors.centerIn: parent
            width: Math.min(parent.width - 120, 820)
            height: Math.min(parent.height - 140, 520)
            radius: 30
            color: Theme.surfaceLow
            border.width: 1; border.color: Theme.outlineVariant
            opacity: prog; scale: 0.92 + 0.08 * prog

            ColumnLayout {
                anchors.fill: parent; anchors.margins: 18; spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "󰆾  " + I18n.s.radarTitle; color: Theme.primary; font.family: Theme.font; font.pixelSize: 13; font.bold: true; Layout.fillWidth: true }
                    Text { text: `Camera: ${ShellState.camX}, ${ShellState.camY} · Zoom ${ShellState.zoomPct}% · ${I18n.s.escClose}`; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10 }
                }

                CanvasMinimap {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    closeOnAction: true
                }
            }
        }
    }
}
