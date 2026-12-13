import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "."

PanelWindow {
    id: pwrWin
    screen: ShellState.focusedScreen

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: ShellState.powerOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: ShellState.powerOpen || pwrBox.prog > 0.01

    readonly property var actions: [
        { key: "L", label: I18n.s.lock,    icon: "󰌾", accent: Theme.primary,   cmd: ["swaylock", "-f", "-c", "141218"] },
        { key: "S", label: I18n.s.suspend,  icon: "󰤄", accent: Theme.secondary, cmd: ["systemctl", "suspend"] },
        { key: "E", label: I18n.s.logout,      icon: "󰍃", accent: Theme.tertiary,  cmd: ["driftwm", "msg", "action", "quit"] },
        { key: "R", label: I18n.s.reboot,   icon: "󰜉", accent: Theme.primary,   cmd: ["systemctl", "reboot"] },
        { key: "P", label: I18n.s.poweroff,    icon: "󰐥", accent: Theme.error,     cmd: ["systemctl", "poweroff"] }
    ]

    function trigger(cmd) {
        ShellState.closeAll();
        Quickshell.execDetached(cmd);
    }

    Item {
        anchors.fill: parent
        focus: ShellState.powerOpen
        Keys.onEscapePressed: ShellState.closeAll()
        Keys.onPressed: (ev) => {
            if (ev.key === Qt.Key_L) trigger(pwrWin.actions[0].cmd);
            else if (ev.key === Qt.Key_S) trigger(pwrWin.actions[1].cmd);
            else if (ev.key === Qt.Key_E) trigger(pwrWin.actions[2].cmd);
            else if (ev.key === Qt.Key_R) trigger(pwrWin.actions[3].cmd);
            else if (ev.key === Qt.Key_P) trigger(pwrWin.actions[4].cmd);
        }

        Rectangle {
            anchors.fill: parent; color: "#b30d0b11"; opacity: pwrBox.prog
            MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
        }

        ColumnLayout {
            id: pwrBox
            property real prog: ShellState.powerOpen ? 1.0 : 0.0
            Behavior on prog { NumberAnimation { duration: ShellState.powerOpen ? 260 : 160; easing.type: ShellState.powerOpen ? Easing.OutExpo : Easing.InCubic } }

            anchors.centerIn: parent
            spacing: 22
            opacity: prog
            scale: 0.90 + 0.10 * prog

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDateTime(ShellState.now, "HH:mm")
                color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 42; font.bold: true
            }

            Row {
                spacing: 14
                Repeater {
                    model: pwrWin.actions
                    delegate: Rectangle {
                        required property var modelData
                        width: 122; height: 132
                        radius: pmH.containsMouse ? 36 : 24
                        color: pmH.containsMouse ? Theme.primaryContainer : Theme.surfaceLow
                        border.width: 1; border.color: pmH.containsMouse ? modelData.accent : Theme.outlineVariant
                        scale: pmH.pressed ? 0.92 : (pmH.containsMouse ? 1.06 : 1.0)
                        Behavior on radius { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                        Behavior on color { ColorAnimation { duration: 160 } }
                        Behavior on scale { SpringAnimation { spring: 5.5; damping: 0.35 } }

                        Column {
                            anchors.centerIn: parent; spacing: 10
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.icon; color: modelData.accent; font.family: Theme.font; font.pixelSize: 32 }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.label; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; font.bold: true }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: `[${modelData.key}]`; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10 }
                        }

                        MouseArea {
                            id: pmH; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: pwrWin.trigger(modelData.cmd)
                        }
                    }
                }
            }
        }
    }
}
