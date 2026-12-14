import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: mmWin
        required property var modelData
        screen: modelData

        readonly property bool activeHere: ShellState.minimapOpen && ShellState.isFocusedScreen(modelData)

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: activeHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: activeHere || mmCard.prog > 0.01

        Item {
            anchors.fill: parent
            focus: mmWin.activeHere
            Keys.onEscapePressed: ShellState.closeAll()

            Rectangle {
                anchors.fill: parent; color: "#88000000"; opacity: mmCard.prog
                MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
            }

            Rectangle {
                id: mmCard
                property real prog: mmWin.activeHere ? 1.0 : 0.0
                Behavior on prog { enabled: Config.animationsEnabled;
                    NumberAnimation {
                        duration: mmWin.activeHere ? Motion.medium1 : Motion.short3
                        easing.type: mmWin.activeHere ? Motion.emphasizedDecelerate : Motion.standardIn
                    }
                }

                anchors.centerIn: parent
                width: Math.min(parent.width - 96, 880)
                height: Math.min(parent.height - 110, 580)
                radius: Theme.shapeXL
                color: Theme.surfaceLow
                border.width: 1; border.color: Theme.outlineVariant
                opacity: prog; scale: 0.92 + 0.08 * prog

                MouseArea { anchors.fill: parent }

                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 18; spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "󰆾  " + I18n.s.radarTitle
                            color: Theme.primary; font.family: Theme.font
                            font.pixelSize: Theme.type.titleSmall.size; font.bold: true
                            Layout.fillWidth: true
                        }
                        Text {
                            text: `${I18n.s.canvasPos}: ${ShellState.camX}, ${ShellState.camY} · ${I18n.s.zoomLabel} ${ShellState.zoomPct}% · ${I18n.s.escClose}`
                            color: Theme.fgOnSurfaceVariant; font.family: Theme.mono
                            font.pixelSize: Theme.type.labelSmall.size
                        }
                    }

                    CanvasMinimap {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        closeOnAction: true
                    }

                    // Barra Bookmark interattiva (Salta / Salva vista corrente / Elimina)
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: ShellState.bookmarks
                            delegate: Rectangle {
                                required property var modelData
                                implicitWidth: bmRow.implicitWidth + 16
                                implicitHeight: 32
                                radius: Theme.shapeFull
                                color: bmMa.containsMouse ? Theme.primaryContainer : Theme.surfaceContainer
                                border.width: 1
                                border.color: Theme.outlineVariant

                                Row {
                                    id: bmRow
                                    anchors.centerIn: parent
                                    spacing: 6
                                    Text {
                                        text: `${modelData.icon} ${modelData.label}`
                                        color: bmMa.containsMouse ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface
                                        font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                    }
                                    Text {
                                        visible: !(["1", "2", "3", "4"].includes(String(modelData.id)))
                                        text: "󰅖"
                                        color: delBm.containsMouse ? Theme.error : Theme.fgOnSurfaceVariant
                                        font.family: Theme.mono; font.pixelSize: 10
                                        MouseArea {
                                            id: delBm; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: ShellState.removeBookmark(modelData.id)
                                        }
                                    }
                                }

                                MouseArea {
                                    id: bmMa
                                    anchors.fill: parent
                                    z: -1
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        ShellState.jumpTo(modelData.x, modelData.y);
                                        ShellState.closeAll();
                                    }
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }

                        // Input rapido nome + Salva vista corrente
                        Rectangle {
                            implicitWidth: 135; implicitHeight: 32; radius: Theme.shapeFull
                            color: Theme.surfaceContainer; border.width: 1; border.color: Theme.outlineVariant
                            TextInput {
                                id: newBmName
                                anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                                verticalAlignment: TextInput.AlignVCenter
                                color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11
                                Keys.onReturnPressed: saveBmBtn.triggerSave()
                            }
                            Text {
                                visible: newBmName.text === ""
                                anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 12
                                text: I18n.s.bookmarkName + "..."
                                color: Theme.fgOnSurfaceVariant; opacity: 0.7; font.family: Theme.font; font.pixelSize: 11
                            }
                        }

                        Rectangle {
                            id: saveBmBtn
                            function triggerSave() {
                                const nextId = String(ShellState.bookmarks.length + 1);
                                const label = newBmName.text.trim() !== "" ? newBmName.text.trim() : (`Z` + nextId);
                                ShellState.addBookmark(label, ShellState.camX, ShellState.camY);
                                newBmName.text = "";
                            }
                            implicitWidth: saveBmTxt.implicitWidth + 20; implicitHeight: 32; radius: Theme.shapeFull
                            color: saveBmMa.containsMouse ? Theme.primary : Theme.primaryContainer
                            Text {
                                id: saveBmTxt
                                anchors.centerIn: parent
                                text: "󰐕  " + I18n.s.saveCurrentView
                                color: saveBmMa.containsMouse ? Theme.fgOnPrimary : Theme.fgOnPrimaryContainer
                                font.family: Theme.font; font.pixelSize: 11; font.bold: true
                            }
                            MouseArea {
                                id: saveBmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: saveBmBtn.triggerSave()
                            }
                        }
                    }
                }
            }
        }
    }
}
