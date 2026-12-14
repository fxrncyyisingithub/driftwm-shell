import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: mpWin
        required property var modelData
        screen: modelData

        readonly property bool activeHere: ShellState.mediaPopoverOpen && ShellState.mediaPopoverScreen === modelData

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: activeHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: activeHere || card.prog > 0.01

        property int tick: 0
        Timer {
            interval: 1000
            running: mpWin.activeHere && ShellState.activePlayer !== null && ShellState.activePlayer.isPlaying
            repeat: true
            onTriggered: mpWin.tick += 1
        }

        function fmtSec(sec) {
            if (!sec || sec < 0 || !isFinite(sec)) return "0:00";
            const total = Math.floor(sec);
            const m = Math.floor(total / 60);
            const s = total % 60;
            return m + ":" + (s < 10 ? "0" + s : String(s));
        }

        readonly property real mediaPos: {
            const _t = tick;
            const p = ShellState.activePlayer;
            if (!p || !p.position) return 0;
            return p.position > 100000 ? p.position / 1000000.0 : p.position;
        }
        readonly property real mediaLen: {
            const p = ShellState.activePlayer;
            if (!p || !p.length) return 0;
            return p.length > 100000 ? p.length / 1000000.0 : p.length;
        }
        readonly property real mediaRatio: mediaLen > 0 ? Math.max(0.0, Math.min(1.0, mediaPos / mediaLen)) : 0.0

        Item {
            anchors.fill: parent
            focus: mpWin.activeHere
            Keys.onEscapePressed: ShellState.closeAll()

            MouseArea {
                anchors.fill: parent
                onClicked: ShellState.closeAll()
            }

            Rectangle {
                id: card
                property real prog: mpWin.activeHere ? 1.0 : 0.0
                Behavior on prog { enabled: Config.animationsEnabled;
                    NumberAnimation {
                        duration: mpWin.activeHere ? Motion.medium1 : Motion.short3
                        easing.type: mpWin.activeHere ? Motion.emphasizedDecelerate : Motion.standardIn
                    }
                }

                anchors.horizontalCenter: parent.horizontalCenter
                y: Config.barPosition === "bottom" ? (parent.height - height - Config.barHeight - 6 + (1.0 - prog) * 14) : (Config.barHeight + 4 + (1.0 - prog) * -14)
                width: 390
                height: 196
                radius: Theme.shapeXL
                color: Theme.surfaceLow
                border.width: 1
                border.color: Theme.outlineVariant
                opacity: prog
                scale: 0.95 + 0.05 * prog

                MouseArea { anchors.fill: parent }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Rectangle {
                            implicitWidth: 74; implicitHeight: 74; radius: Theme.shapeL
                            color: Theme.tertiaryContainer; clip: true
                            Image {
                                id: artImg
                                anchors.fill: parent
                                fillMode: Image.PreserveAspectCrop
                                source: ShellState.activePlayer ? ShellState.activePlayer.trackArtUrl : ""
                            }
                            Text {
                                visible: artImg.status !== Image.Ready
                                anchors.centerIn: parent
                                text: "󰎈"
                                color: Theme.fgOnTertiaryContainer
                                font.family: Theme.mono; font.pixelSize: 26
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Rectangle {
                                visible: ShellState.activePlayer !== null
                                implicitWidth: idLbl.implicitWidth + 12; implicitHeight: 20; radius: 10
                                color: Theme.tertiaryContainer
                                Text {
                                    id: idLbl; anchors.centerIn: parent
                                    text: ShellState.activePlayer ? (ShellState.activePlayer.identity || "MPRIS") : ""
                                    color: Theme.fgOnTertiaryContainer
                                    font.family: Theme.font; font.pixelSize: 9; font.bold: true
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: (ShellState.activePlayer && ShellState.activePlayer.trackTitle) ? ShellState.activePlayer.trackTitle : I18n.s.noPlayback
                                color: Theme.fgOnSurface
                                font.family: Theme.font; font.pixelSize: 13; font.bold: true
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: ShellState.activePlayer ? (ShellState.activePlayer.trackArtist || "") : I18n.s.startMediaHint
                                color: Theme.fgOnSurfaceVariant
                                font.family: Theme.font; font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                        }
                    }

                    // Progress bar
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Rectangle {
                            Layout.fillWidth: true; height: 6; radius: 3
                            color: Theme.surfaceMax
                            Rectangle {
                                width: parent.width * mpWin.mediaRatio
                                height: parent.height; radius: 3
                                color: Theme.tertiary
                                Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(220) } }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: mpWin.fmtSec(mpWin.mediaPos); color: Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 9 }
                            Item { Layout.fillWidth: true }
                            Text { text: mpWin.fmtSec(mpWin.mediaLen); color: Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 9 }
                        }
                    }

                    // Controlli
                    RowLayout {
                        Layout.fillWidth: true
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            implicitWidth: 36; implicitHeight: 34; radius: 17
                            color: prevB.containsMouse ? Theme.surfaceMax : Theme.surfaceHigh
                            Text { anchors.centerIn: parent; text: "󰒮"; color: Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 15 }
                            MouseArea { id: prevB; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoPrevious) ShellState.activePlayer.previous() }
                        }
                        Rectangle {
                            implicitWidth: 52; implicitHeight: 34; radius: (ShellState.activePlayer && ShellState.activePlayer.isPlaying) ? 12 : 17
                            color: Theme.tertiary
                            Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(180); easing.type: Easing.OutBack } }
                            Text {
                                anchors.centerIn: parent
                                text: (ShellState.activePlayer && ShellState.activePlayer.isPlaying) ? "󰏤" : "󰐊"
                                color: Theme.fgOnPrimary; font.family: Theme.mono; font.pixelSize: 17
                            }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canTogglePlaying) ShellState.activePlayer.togglePlaying() }
                        }
                        Rectangle {
                            implicitWidth: 36; implicitHeight: 34; radius: 17
                            color: nextB.containsMouse ? Theme.surfaceMax : Theme.surfaceHigh
                            Text { anchors.centerIn: parent; text: "󰒭"; color: Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 15 }
                            MouseArea { id: nextB; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoNext) ShellState.activePlayer.next() }
                        }
                        Item { Layout.fillWidth: true }
                    }
                }
            }
        }
    }
}
