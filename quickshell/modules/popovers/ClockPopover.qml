import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: cpWin
        required property var modelData
        screen: modelData

        readonly property bool activeHere: ShellState.clockPopoverOpen && ShellState.clockPopoverScreen === modelData

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: activeHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: activeHere || card.prog > 0.01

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

        onActiveHereChanged: {
            if (activeHere) calOffsetMonths = 0;
        }

        Item {
            anchors.fill: parent
            focus: cpWin.activeHere
            Keys.onEscapePressed: ShellState.closeAll()

            MouseArea {
                anchors.fill: parent
                onClicked: ShellState.closeAll()
            }

            Rectangle {
                id: card
                property real prog: cpWin.activeHere ? 1.0 : 0.0
                Behavior on prog { enabled: Config.animationsEnabled;
                    NumberAnimation {
                        duration: cpWin.activeHere ? Motion.medium1 : Motion.short3
                        easing.type: cpWin.activeHere ? Motion.emphasizedDecelerate : Motion.standardIn
                    }
                }

                anchors.horizontalCenter: parent.horizontalCenter
                y: Config.barPosition === "bottom" ? (parent.height - height - Config.barHeight - 6 + (1.0 - prog) * 14) : (Config.barHeight + 4 + (1.0 - prog) * -14)
                width: Math.min(parent.width - 48, 660)
                height: 332
                radius: Theme.shapeXL
                color: Theme.surfaceLow
                border.width: 1
                border.color: Theme.outlineVariant
                opacity: prog
                scale: 0.95 + 0.05 * prog

                MouseArea { anchors.fill: parent }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 14

                    // Colonna sinistra: Calendario
                    Rectangle {
                        Layout.preferredWidth: 274
                        Layout.fillHeight: true
                        radius: Theme.shapeL
                        color: Theme.surfaceContainer

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: I18n.locale.toString(cpWin.calDate, I18n.s.monthYear).toUpperCase()
                                    color: Theme.primary
                                    font.family: Theme.font
                                    font.pixelSize: Theme.type.labelMedium.size
                                    font.bold: true
                                    Layout.fillWidth: true
                                }
                                Rectangle {
                                    implicitWidth: 24; implicitHeight: 24; radius: 12
                                    color: prevMa.containsMouse ? Theme.surfaceHigh : "transparent"
                                    Text { anchors.centerIn: parent; text: "󰅁"; color: Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 13 }
                                    MouseArea { id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cpWin.calOffsetMonths -= 1 }
                                }
                                Rectangle {
                                    implicitWidth: 24; implicitHeight: 24; radius: 12
                                    color: todMa.containsMouse ? Theme.surfaceHigh : "transparent"
                                    Text { anchors.centerIn: parent; text: "󰃭"; color: Theme.primary; font.family: Theme.mono; font.pixelSize: 12 }
                                    MouseArea { id: todMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cpWin.calOffsetMonths = 0 }
                                }
                                Rectangle {
                                    implicitWidth: 24; implicitHeight: 24; radius: 12
                                    color: nextMa.containsMouse ? Theme.surfaceHigh : "transparent"
                                    Text { anchors.centerIn: parent; text: "󰅂"; color: Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 13 }
                                    MouseArea { id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cpWin.calOffsetMonths += 1 }
                                }
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 7
                                columnSpacing: 2
                                rowSpacing: 4

                                Repeater {
                                    model: I18n.s.weekDays
                                    delegate: Text {
                                        required property string modelData
                                        Layout.fillWidth: true
                                        horizontalAlignment: Text.AlignHCenter
                                        text: modelData
                                        color: Theme.fgOnSurfaceVariant
                                        font.family: Theme.font
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                }

                                Repeater {
                                    model: cpWin.calDays
                                    delegate: Rectangle {
                                        required property var modelData
                                        Layout.fillWidth: true
                                        implicitHeight: 26
                                        radius: 13
                                        color: modelData.today ? Theme.primary : "transparent"
                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.num
                                            color: modelData.today ? Theme.fgOnPrimary : Theme.fgOnSurface
                                            font.family: Theme.mono
                                            font.pixelSize: 11
                                            font.bold: modelData.today
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 30
                                radius: Theme.shapeFull
                                color: dashGo.containsMouse ? Theme.primaryContainer : Theme.surfaceHigh
                                Text {
                                    anchors.centerIn: parent
                                    text: "󰕮  " + I18n.s.csDash
                                    color: dashGo.containsMouse ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface
                                    font.family: Theme.font
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                                MouseArea {
                                    id: dashGo; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: ShellState.toggleDashboard()
                                }
                            }
                        }
                    }

                    // Colonna destra: Notifiche recenti
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.shapeL
                        color: Theme.surfaceContainer

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: (NotificationService.dnd ? "󰂛 " : "󰂚 ") + I18n.s.notificationsTitle
                                    color: Theme.primary
                                    font.family: Theme.font
                                    font.pixelSize: Theme.type.labelMedium.size
                                    font.bold: true
                                    Layout.fillWidth: true
                                }
                                Rectangle {
                                    implicitWidth: 28; implicitHeight: 24; radius: 12
                                    color: NotificationService.dnd ? Theme.tertiaryContainer : Theme.surfaceHigh
                                    Text {
                                        anchors.centerIn: parent
                                        text: NotificationService.dnd ? "󰂛" : "󰂚"
                                        color: NotificationService.dnd ? Theme.fgOnTertiaryContainer : Theme.fgOnSurfaceVariant
                                        font.family: Theme.mono; font.pixelSize: 12
                                    }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: NotificationService.toggleDnd() }
                                }
                                Rectangle {
                                    visible: NotificationService.historyCount > 0
                                    implicitWidth: 28; implicitHeight: 24; radius: 12
                                    color: clrAllMa.containsMouse ? Theme.errorContainer : Theme.surfaceHigh
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰆴"
                                        color: clrAllMa.containsMouse ? Theme.fgOnErrorContainer : Theme.fgOnSurfaceVariant
                                        font.family: Theme.mono; font.pixelSize: 12
                                    }
                                    MouseArea { id: clrAllMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: NotificationService.clearHistory() }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Text {
                                    anchors.centerIn: parent
                                    visible: NotificationService.historyCount === 0
                                    text: I18n.s.noNotifications
                                    color: Theme.fgOnSurfaceVariant
                                    font.family: Theme.font
                                    font.pixelSize: Theme.type.bodySmall.size
                                }

                                Flickable {
                                    anchors.fill: parent
                                    contentHeight: popNotifCol.implicitHeight
                                    clip: true
                                    boundsBehavior: Flickable.StopAtBounds

                                    Column {
                                        id: popNotifCol
                                        width: parent.width
                                        spacing: 6

                                        Repeater {
                                            model: NotificationService.history.slice(0, 12)
                                            delegate: Rectangle {
                                                required property var modelData
                                                width: popNotifCol.width
                                                height: nRow.implicitHeight + 14
                                                radius: Theme.shapeM
                                                color: Theme.surfaceHigh
                                                border.width: 1
                                                border.color: !modelData.read ? Theme.primary : Theme.outlineVariant

                                                RowLayout {
                                                    id: nRow
                                                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 7 }
                                                    spacing: 8

                                                    Text {
                                                        text: NotificationService.glyph(modelData)
                                                        color: NotificationService.isCritical(modelData) ? Theme.error : Theme.primary
                                                        font.family: Theme.mono; font.pixelSize: 14
                                                    }

                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        spacing: 1
                                                        Text {
                                                            Layout.fillWidth: true
                                                            text: modelData.summary || modelData.app || ""
                                                            color: Theme.fgOnSurface
                                                            font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                                            elide: Text.ElideRight
                                                        }
                                                        Text {
                                                            visible: (modelData.body || "").length > 0
                                                            Layout.fillWidth: true
                                                            text: modelData.body || ""
                                                            color: Theme.fgOnSurfaceVariant
                                                            font.family: Theme.font; font.pixelSize: 10
                                                            elide: Text.ElideRight
                                                        }
                                                    }

                                                    Text {
                                                        text: "󰅖"
                                                        color: xMa.containsMouse ? Theme.error : Theme.fgOnSurfaceVariant
                                                        font.family: Theme.mono; font.pixelSize: 11
                                                        MouseArea {
                                                            id: xMa; anchors.fill: parent; anchors.margins: -5; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                                            onClicked: NotificationService.removeHistory(modelData)
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 28
                                radius: Theme.shapeFull
                                color: allNcMa.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                                Text {
                                    anchors.centerIn: parent
                                    text: `${I18n.s.notificationCenter} (${NotificationService.historyCount})`
                                    color: allNcMa.containsMouse ? Theme.fgOnSecondaryContainer : Theme.fgOnSurfaceVariant
                                    font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                }
                                MouseArea {
                                    id: allNcMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: ShellState.toggleNotifications()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
