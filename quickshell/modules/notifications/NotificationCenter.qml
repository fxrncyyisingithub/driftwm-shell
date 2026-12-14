import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../.."

// Notification centre (replaces swaync), toggled from the bar / mod+n.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: ncWin
        required property var modelData
        screen: modelData

        readonly property bool activeHere: ShellState.notificationsOpen && ShellState.isFocusedScreen(modelData)

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: activeHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: activeHere || ncCard.prog > 0.01

        Item {
            anchors.fill: parent
            focus: ncWin.activeHere
            Keys.onEscapePressed: ShellState.closeAll()

            Rectangle {
                anchors.fill: parent; color: "#99000000"; opacity: ncCard.prog
                MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
            }

            Rectangle {
                id: ncCard
                property real prog: ncWin.activeHere ? 1.0 : 0.0
                Behavior on prog { enabled: Config.animationsEnabled;
                    NumberAnimation {
                        duration: ncWin.activeHere ? Motion.medium1 : Motion.short3
                        easing.type: ncWin.activeHere ? Motion.emphasizedDecelerate : Motion.standardIn
                    }
                }

                anchors.centerIn: parent
                width: Math.min(parent.width - 120, 560)
                height: Math.min(parent.height - 140, 620)
                radius: Theme.shapeXL
                color: Theme.surfaceLow
                border.width: 1; border.color: Theme.outlineVariant
                opacity: prog; scale: 0.94 + 0.06 * prog

                MouseArea { anchors.fill: parent }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Text {
                            text: (NotificationService.dnd ? "󰂛  " : "󰂚  ") + I18n.s.notificationsTitle
                            color: Theme.primary
                            font.family: Theme.font
                            font.pixelSize: Theme.type.titleSmall.size
                            font.bold: true
                            Layout.fillWidth: true
                        }
                        Rectangle {
                            implicitWidth: dndTxt.implicitWidth + 24; implicitHeight: 28; radius: Theme.shapeFull
                            color: NotificationService.dnd ? Theme.tertiaryContainer : Theme.surfaceHigh
                            border.width: 1; border.color: Theme.outlineVariant
                            Text {
                                id: dndTxt
                                anchors.centerIn: parent
                                text: I18n.s.dnd
                                color: NotificationService.dnd ? Theme.fgOnTertiaryContainer : Theme.fgOnSurfaceVariant
                                font.family: Theme.font
                                font.pixelSize: Theme.type.labelSmall.size
                                font.bold: true
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NotificationService.toggleDnd()
                            }
                        }
                        Text {
                            text: "󰅖"
                            color: ncClose.containsMouse ? Theme.error : Theme.fgOnSurfaceVariant
                            font.family: Theme.mono
                            font.pixelSize: 14
                            MouseArea {
                                id: ncClose
                                anchors.fill: parent
                                anchors.margins: -8
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: ShellState.closeAll()
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.outlineVariant }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Text {
                            anchors.centerIn: parent
                            visible: NotificationService.history.length === 0
                            text: I18n.s.noNotifications
                            color: Theme.fgOnSurfaceVariant
                            font.family: Theme.font
                            font.pixelSize: Theme.type.bodyMedium.size
                        }

                        Flickable {
                            anchors.fill: parent
                            contentHeight: ncList.implicitHeight
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds

                            Column {
                                id: ncList
                                width: parent.width
                                spacing: 8

                                Repeater {
                                    model: NotificationService.history

                                    delegate: Rectangle {
                                        id: row
                                        required property var modelData
                                        readonly property bool critical: NotificationService.isCritical(modelData)

                                        width: ncList.width
                                        height: rowBody.implicitHeight + 22
                                        radius: Theme.shapeM
                                        color: rowHover.containsMouse ? Theme.surfaceHigh : Theme.surfaceContainer
                                        border.width: 1
                                        border.color: row.critical ? Theme.error : (!modelData.read ? Theme.primary : Theme.outlineVariant)

                                        MouseArea {
                                            id: rowHover
                                            anchors.fill: parent
                                            z: -1
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: NotificationService.markRead(row.modelData)
                                        }

                                        Row {
                                            id: rowBody
                                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 11 }
                                            spacing: 10

                                            Item {
                                                width: 24; height: 24
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: NotificationService.glyph(row.modelData)
                                                    color: row.critical ? Theme.error : Theme.primary
                                                    font.family: Theme.mono
                                                    font.pixelSize: 16
                                                }
                                                Rectangle {
                                                    visible: !row.modelData.read
                                                    width: 7; height: 7; radius: 3.5
                                                    anchors { top: parent.top; right: parent.right }
                                                    color: row.critical ? Theme.error : Theme.primary
                                                }
                                            }

                                            Column {
                                                width: parent.width - 58
                                                spacing: 3
                                                Text {
                                                    width: parent.width
                                                    text: ((row.modelData.app || "") !== "" ? row.modelData.app : I18n.s.notificationsTitle) + "  ·  " + I18n.formatTime(new Date(row.modelData.time), "HH:mm")
                                                    color: Theme.fgOnSurfaceVariant
                                                    font.family: Theme.font
                                                    font.pixelSize: Theme.type.labelSmall.size
                                                    elide: Text.ElideRight
                                                }
                                                Text {
                                                    width: parent.width
                                                    text: row.modelData.summary || ""
                                                    color: Theme.fgOnSurface
                                                    font.family: Theme.font
                                                    font.pixelSize: Theme.type.bodyMedium.size
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }
                                                Text {
                                                    visible: (row.modelData.body || "").length > 0
                                                    width: parent.width
                                                    text: row.modelData.body || ""
                                                    color: Theme.fgOnSurfaceVariant
                                                    font.family: Theme.font
                                                    font.pixelSize: Theme.type.bodySmall.size
                                                    wrapMode: Text.WordWrap
                                                    maximumLineCount: 3
                                                    elide: Text.ElideRight
                                                }
                                                Row {
                                                    visible: !!(row.modelData.alive && row.modelData.actions && row.modelData.actions.length > 0)
                                                    spacing: 6
                                                    Repeater {
                                                        model: row.modelData.actions || []
                                                        delegate: Rectangle {
                                                            required property var modelData
                                                            implicitWidth: actTxt.implicitWidth + 16
                                                            implicitHeight: 24
                                                            radius: Theme.shapeFull
                                                            color: actMa.containsMouse ? Theme.primaryContainer : Theme.surfaceHigh
                                                            Text {
                                                                id: actTxt
                                                                anchors.centerIn: parent
                                                                text: modelData.text || ""
                                                                color: actMa.containsMouse ? Theme.fgOnPrimaryContainer : Theme.primary
                                                                font.family: Theme.font
                                                                font.pixelSize: Theme.type.labelSmall.size
                                                                font.bold: true
                                                            }
                                                            MouseArea {
                                                                id: actMa
                                                                anchors.fill: parent
                                                                hoverEnabled: true
                                                                cursorShape: Qt.PointingHandCursor
                                                                onClicked: NotificationService.invoke(row.modelData, modelData)
                                                            }
                                                        }
                                                    }
                                                }
                                            }

                                            Text {
                                                text: "󰅖"
                                                color: rowClose.containsMouse ? Theme.error : Theme.fgOnSurfaceVariant
                                                font.family: Theme.mono
                                                font.pixelSize: 12
                                                MouseArea {
                                                    id: rowClose
                                                    anchors.fill: parent
                                                    anchors.margins: -6
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: NotificationService.removeHistory(row.modelData)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Text {
                            text: `${NotificationService.historyCount} · ${I18n.s.history}`
                            color: Theme.fgOnSurfaceVariant
                            font.family: Theme.mono
                            font.pixelSize: Theme.type.labelSmall.size
                            Layout.fillWidth: true
                        }
                        Rectangle {
                            implicitWidth: mAllTxt.implicitWidth + 24; implicitHeight: 30; radius: Theme.shapeFull
                            color: mAll.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                            border.width: 1; border.color: Theme.outlineVariant
                            Text { id: mAllTxt; anchors.centerIn: parent; text: I18n.s.markAllRead; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: Theme.type.labelSmall.size; font.bold: true }
                            MouseArea { id: mAll; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: NotificationService.markAllRead() }
                        }
                        Rectangle {
                            implicitWidth: cAllTxt.implicitWidth + 24; implicitHeight: 30; radius: Theme.shapeFull
                            color: cAll.containsMouse ? Theme.errorContainer : Theme.surfaceHigh
                            border.width: 1; border.color: Theme.outlineVariant
                            Text { id: cAllTxt; anchors.centerIn: parent; text: I18n.s.clearAll; color: cAll.containsMouse ? Theme.fgOnErrorContainer : Theme.error; font.family: Theme.font; font.pixelSize: Theme.type.labelSmall.size; font.bold: true }
                            MouseArea { id: cAll; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: NotificationService.clearHistory() }
                        }
                    }
                }
            }
        }
    }
}
