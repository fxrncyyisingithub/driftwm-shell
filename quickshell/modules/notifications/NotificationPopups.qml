import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../.."

// Transient notification toasts, top-right of the focused output.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: popWin
        required property var modelData
        screen: modelData

        readonly property bool activeHere: ShellState.isFocusedScreen(modelData)
        readonly property var items: NotificationService.live.slice(0, 4)

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; right: true }
        margins.top: 60
        margins.right: 14
        implicitWidth: 396
        implicitHeight: Math.max(0, stack.implicitHeight)
        color: "transparent"
        visible: activeHere && !NotificationService.dnd && !ShellState.lockRequested && items.length > 0

        Column {
            id: stack
            width: parent.width
            spacing: 10

            Repeater {
                model: popWin.items

                delegate: Rectangle {
                    id: card
                    required property var modelData
                    readonly property bool critical: NotificationService.isCritical(modelData)
                    readonly property int timeoutMs: card.critical ? 12000 : Math.max(2500, (typeof Config.notificationsTimeout === "number" && Config.notificationsTimeout > 0) ? Config.notificationsTimeout : 5000)

                    property real life: 1.0
                    property real enterProg: 0.0

                    Component.onCompleted: enterProg = 1.0

                    width: stack.width
                    height: content.implicitHeight + 28
                    radius: Theme.shapeL
                    color: cardHover.containsMouse ? Theme.surfaceHigh : Theme.surfaceContainer
                    border.width: 1
                    border.color: card.critical ? Theme.error : Theme.outlineVariant
                    opacity: 0.98 * enterProg

                    Behavior on enterProg {
                        enabled: Config.animationsEnabled
                        NumberAnimation { duration: Motion.medium1; easing.type: Motion.emphasizedDecelerate }
                    }
                    Behavior on color {
                        enabled: Config.animationsEnabled
                        ColorAnimation { duration: Motion.short2 }
                    }

                    transform: Translate { x: (1.0 - card.enterProg) * 32 }

                    NumberAnimation {
                        id: lifeAnim
                        target: card
                        property: "life"
                        from: 1.0
                        to: 0.0
                        duration: card.timeoutMs
                        running: true
                        paused: cardHover.containsMouse
                        onFinished: if (card.life <= 0.01) NotificationService.dismiss(card.modelData)
                    }

                    MouseArea {
                        id: cardHover
                        anchors.fill: parent
                        z: -1
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: NotificationService.dismiss(card.modelData)
                    }

                    Column {
                        id: content
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                        spacing: 6

                        Row {
                            width: parent.width
                            spacing: 8
                            Text {
                                text: NotificationService.glyph(card.modelData)
                                color: card.critical ? Theme.error : Theme.primary
                                font.family: Theme.mono
                                font.pixelSize: 16
                            }
                            Text {
                                width: parent.width - 52
                                text: (card.modelData.app || "") !== "" ? card.modelData.app : I18n.s.notificationsTitle
                                color: Theme.fgOnSurfaceVariant
                                font.family: Theme.font
                                font.pixelSize: Theme.type.labelMedium.size
                                font.weight: 600
                                elide: Text.ElideRight
                            }
                            Text {
                                text: "󰅖"
                                color: closeHover.containsMouse ? Theme.error : Theme.fgOnSurfaceVariant
                                font.family: Theme.mono
                                font.pixelSize: 13
                                MouseArea {
                                    id: closeHover
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: NotificationService.dismiss(card.modelData)
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            text: card.modelData.summary || ""
                            color: Theme.fgOnSurface
                            font.family: Theme.font
                            font.pixelSize: Theme.type.bodyLarge.size
                            font.weight: 600
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        Text {
                            visible: (card.modelData.body || "").length > 0
                            width: parent.width
                            text: card.modelData.body || ""
                            color: Theme.fgOnSurfaceVariant
                            font.family: Theme.font
                            font.pixelSize: Theme.type.bodyMedium.size
                            wrapMode: Text.WordWrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }

                        RowLayout {
                            visible: (card.modelData.progress !== undefined && card.modelData.progress >= 0)
                            width: parent.width
                            spacing: 8
                            Rectangle {
                                Layout.fillWidth: true
                                height: 6
                                radius: 3
                                color: Theme.surfaceMax
                                Rectangle {
                                    width: parent.width * Math.max(0, Math.min(1, (card.modelData.progress || 0) / 100.0))
                                    height: parent.height
                                    radius: 3
                                    color: Theme.secondary
                                }
                            }
                            Text {
                                text: `${Math.round(card.modelData.progress || 0)}%`
                                color: Theme.fgOnSurfaceVariant
                                font.family: Theme.mono
                                font.pixelSize: 10
                                font.bold: true
                            }
                        }

                        Row {
                            visible: !!(card.modelData.actions && card.modelData.actions.length > 0)
                            width: parent.width
                            spacing: 8

                            Repeater {
                                model: card.modelData.actions || []
                                delegate: Rectangle {
                                    required property var modelData
                                    implicitWidth: atext.implicitWidth + 22
                                    implicitHeight: 30
                                    radius: Theme.shapeFull
                                    color: ah.containsMouse ? Theme.primaryContainer : Theme.surfaceHigh
                                    border.width: 1
                                    border.color: Theme.outlineVariant
                                    Text {
                                        id: atext
                                        anchors.centerIn: parent
                                        text: modelData.text || ""
                                        color: ah.containsMouse ? Theme.fgOnPrimaryContainer : Theme.primary
                                        font.family: Theme.font
                                        font.pixelSize: Theme.type.labelMedium.size
                                        font.weight: 600
                                    }
                                    MouseArea {
                                        id: ah
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: NotificationService.invoke(card.modelData, modelData)
                                    }
                                }
                            }
                        }

                        // Barra countdown live, incassata dentro il padding della card
                        Item { width: 1; height: 2 }
                        Rectangle {
                            width: parent.width
                            height: 4
                            radius: 2
                            color: Theme.surfaceMax

                            Rectangle {
                                anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                                width: parent.width * Math.max(0.0, Math.min(1.0, card.life))
                                radius: 2
                                color: card.critical ? Theme.error : Theme.primary
                                opacity: cardHover.containsMouse ? 0.45 : 0.95
                            }
                        }
                    }
                }
            }
        }
    }
}
