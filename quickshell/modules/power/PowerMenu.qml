import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: pwrWin
        required property var modelData
        screen: modelData

        readonly property bool activeHere: ShellState.powerOpen && ShellState.isFocusedScreen(modelData)

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: activeHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: activeHere || pwrBox.prog > 0.01

        readonly property var actions: [
            { key: "L", label: I18n.s.lock,     icon: "󰌾", accent: Theme.primary,   cmd: ["drift-shell", "lock"] },
            { key: "S", label: I18n.s.suspend,  icon: "󰤄", accent: Theme.secondary, cmd: ["systemctl", "suspend"] },
            { key: "E", label: I18n.s.logout,   icon: "󰍃", accent: Theme.tertiary,  cmd: ["driftwm", "msg", "action", "quit"] },
            { key: "R", label: I18n.s.reboot,   icon: "󰜉", accent: Theme.primary,   cmd: ["systemctl", "reboot"] },
            { key: "P", label: I18n.s.poweroff, icon: "󰐥", accent: Theme.error,     cmd: ["systemctl", "poweroff"] }
        ]

        function trigger(cmd) {
            ShellState.closeAll();
            Quickshell.execDetached(cmd);
        }

        Item {
            anchors.fill: parent
            focus: pwrWin.activeHere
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
                property real prog: pwrWin.activeHere ? 1.0 : 0.0
                Behavior on prog { enabled: Config.animationsEnabled;
                    NumberAnimation {
                        duration: pwrWin.activeHere ? Motion.medium1 : Motion.short3
                        easing.type: pwrWin.activeHere ? Motion.emphasizedDecelerate : Motion.standardIn
                    }
                }

                anchors.centerIn: parent
                spacing: 22
                opacity: prog
                scale: 0.90 + 0.10 * prog

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: I18n.formatTime(ShellState.now, Config.clockFormat)
                    color: Theme.fgOnSurface; font.family: Theme.mono
                    font.pixelSize: Theme.type.displaySmall.size; font.bold: true
                }

                Row {
                    spacing: 14
                    Repeater {
                        model: pwrWin.actions
                        delegate: Rectangle {
                            required property var modelData
                            width: 122; height: 132
                            radius: pmH.containsMouse ? Theme.shapeXLIncreased : Theme.shapeXL
                            color: pmH.containsMouse ? Theme.primaryContainer : Theme.surfaceLow
                            border.width: 1; border.color: pmH.containsMouse ? modelData.accent : Theme.outlineVariant
                            scale: pmH.pressed ? 0.92 : (pmH.containsMouse ? 1.06 : 1.0)
                            Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.medium2; easing.type: Motion.emphasized } }
                            Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.short3 } }
                            Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: Motion.snappySpring; damping: Motion.snappyDamping } }

                            Column {
                                anchors.centerIn: parent; spacing: 10
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.icon; color: modelData.accent; font.family: Theme.font; font.pixelSize: 32 }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.label; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: Theme.type.labelLarge.size; font.bold: true }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: `[${modelData.key}]`; color: Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: Theme.type.labelSmall.size }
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
}
