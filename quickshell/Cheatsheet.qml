import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "."

PanelWindow {
    id: csWin
    screen: ShellState.focusedScreen

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: ShellState.cheatsheetOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: ShellState.cheatsheetOpen || csCard.prog > 0.01

    readonly property var groups: [
        {
            title: I18n.s.csGroup1,
            items: [
                ["Super + G",       I18n.s.csDash],
                ["Super + M",       I18n.s.csMap],
                ["Super + Esc",     I18n.s.csPower],
                ["Super + F1",      I18n.s.csHelp],
                ["Super + N",       I18n.s.csNotif],
                ["Super + Shift+T", I18n.s.csTheme],
                ["Super + Shift+C", I18n.s.csReloadWm],
                ["Super + Shift+R", I18n.s.csReloadQs]
            ]
        },
        {
            title: I18n.s.csGroup2,
            items: [
                ["Super + 1..4",    I18n.s.csBm],
                ["Super + A / 0",   I18n.s.csOrigin],
                ["Super + W / Z",   I18n.s.csOverview],
                ["Super + C / F",   I18n.s.csCenter],
                ["Super + T / X",   I18n.s.csPin],
                ["Super + Q",       I18n.s.csClose],
                [I18n.s.kDragL,     I18n.s.csDrag],
                [I18n.s.kDragR,     I18n.s.csResize]
            ]
        },
        {
            title: I18n.s.csGroup3,
            items: [
                [I18n.s.kEnter,     I18n.s.csTerm],
                ["Super + D",       I18n.s.csLauncher],
                ["Super + B",       I18n.s.csBrowser],
                ["Super + E",       I18n.s.csFiles],
                ["Super + Shift+E", I18n.s.csEmacs],
                ["Super + V",       I18n.s.csClip],
                ["Super + Shift+O", I18n.s.csOcr],
                ["Super + Shift+P", I18n.s.csPick]
            ]
        }
    ]

    Item {
        anchors.fill: parent
        focus: ShellState.cheatsheetOpen
        Keys.onEscapePressed: ShellState.closeAll()

        Rectangle {
            anchors.fill: parent; color: "#99000000"; opacity: csCard.prog
            MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
        }

        Rectangle {
            id: csCard
            property real prog: ShellState.cheatsheetOpen ? 1.0 : 0.0
            Behavior on prog { NumberAnimation { duration: ShellState.cheatsheetOpen ? 260 : 160; easing.type: ShellState.cheatsheetOpen ? Easing.OutExpo : Easing.InCubic } }

            anchors.centerIn: parent
            width: Math.min(parent.width - 80, 940)
            height: csCol.implicitHeight + 44
            radius: 30
            color: Theme.surfaceLow
            border.width: 1; border.color: Theme.outlineVariant
            opacity: prog; scale: 0.93 + 0.07 * prog

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: csCol
                anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                anchors.margins: 22; spacing: 18

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    Text {
                        text: "󰌌  " + I18n.s.csHeader
                        color: Theme.primary; font.family: Theme.font; font.pixelSize: 14; font.bold: true
                        Layout.fillWidth: true
                    }
                    Rectangle {
                        implicitWidth: 42; implicitHeight: 26; radius: 13
                        color: csLang.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                        border.width: 1; border.color: Theme.outlineVariant
                        Text {
                            anchors.centerIn: parent
                            text: I18n.lang.toUpperCase()
                            color: csLang.containsMouse ? Theme.fgOnSecondaryContainer : Theme.primary
                            font.family: Theme.font; font.pixelSize: 10; font.bold: true
                        }
                        MouseArea { id: csLang; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: I18n.toggleLang() }
                    }
                    Text { text: I18n.s.csEsc; color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10 }
                }

                RowLayout {
                    Layout.fillWidth: true; spacing: 14
                    Repeater {
                        model: csWin.groups
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true; Layout.alignment: Qt.AlignTop
                            implicitHeight: gCol.implicitHeight + 24
                            radius: 22; color: Theme.surfaceContainer

                            ColumnLayout {
                                id: gCol
                                anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 14
                                spacing: 8

                                Text { text: modelData.title; color: Theme.tertiary; font.family: Theme.font; font.pixelSize: 10; font.bold: true }

                                Repeater {
                                    model: modelData.items
                                    delegate: RowLayout {
                                        required property var modelData
                                        Layout.fillWidth: true; spacing: 8
                                        Rectangle {
                                            implicitWidth: kTxt.implicitWidth + 12; implicitHeight: 22; radius: 8
                                            color: Theme.surfaceHigh
                                            Text { id: kTxt; anchors.centerIn: parent; text: modelData[0]; color: Theme.primary; font.family: Theme.font; font.pixelSize: 10; font.bold: true }
                                        }
                                        Text { text: modelData[1]; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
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
