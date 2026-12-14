import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import QtQuick
import QtQuick.Layouts
import "../.."

// Native wlroots session lock with PAM authentication & M3 Expressive motion.
Scope {
    id: root

    property string authError: ""
    property bool authBusy: false
    property bool promptReady: false
    property bool unlocking: false
    property int attempt: 0

    function begin() {
        authError = "";
        authBusy = true;
        promptReady = false;
        unlocking = false;
        if (!pam.active) pam.start();
    }

    function submit(pw) {
        if (!ShellState.lockRequested || unlocking) return;
        authBusy = true;
        authError = "";
        if (!pam.active) { pam.start(); return; }
        if (pam.responseRequired) pam.respond(pw);
    }

    function unlockedNow() {
        authError = "";
        authBusy = false;
        promptReady = false;
        unlocking = true;
        if (Config.animationsEnabled) {
            unlockDelay.restart();
        } else {
            _finishUnlock();
        }
    }

    function _finishUnlock() {
        ShellState.lockRequested = false;
        unlocking = false;
        lock.unlock();
    }

    Timer {
        id: unlockDelay
        interval: 180
        repeat: false
        onTriggered: root._finishUnlock()
    }

    WlSessionLock {
        id: lock
        locked: ShellState.lockRequested

        onLockedChanged: if (locked) root.begin()

        surface: Component {
            WlSessionLockSurface {
                id: surf
                color: "transparent"

                property real enterProg: 0.0
                property real visProg: root.unlocking ? 0.0 : enterProg

                Behavior on visProg {
                    enabled: Config.animationsEnabled
                    NumberAnimation {
                        duration: root.unlocking ? Motion.short3 : Motion.medium3
                        easing.type: root.unlocking ? Motion.standardIn : Motion.emphasizedDecelerate
                    }
                }

                Component.onCompleted: {
                    enterProg = 1.0;
                    if (root.promptReady) pw.input.forceActiveFocus();
                }

                Rectangle {
                    anchors.fill: parent
                    color: Theme.bgBase
                    opacity: 0.96 * surf.visProg
                }

                Rectangle {
                    id: aura
                    property real pulse: 0.0
                    SequentialAnimation on pulse {
                        running: Config.animationsEnabled && !root.unlocking
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.0; to: 1.0; duration: 4200; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 1.0; to: 0.0; duration: 4200; easing.type: Easing.InOutSine }
                    }
                    anchors.fill: parent
                    opacity: surf.visProg
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.10 + 0.08 * aura.pulse) }
                        GradientStop { position: 0.55; color: Qt.rgba(Theme.tertiary.r, Theme.tertiary.g, Theme.tertiary.b, 0.04 + 0.04 * (1.0 - aura.pulse)) }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                Row {
                    anchors { top: parent.top; right: parent.right; margins: 24 }
                    spacing: 10
                    opacity: surf.visProg
                    transform: Translate { y: (1.0 - surf.visProg) * -14 }

                    Rectangle {
                        implicitWidth: stRow.implicitWidth + 24; implicitHeight: 34; radius: 17
                        color: Theme.surfaceContainer
                        border.width: 1; border.color: Theme.outlineVariant
                        Row {
                            id: stRow; anchors.centerIn: parent; spacing: 12
                            Text {
                                text: ShellState.netType === "wifi" ? "󰖩" : (ShellState.netType === "ethernet" ? "󰈀" : "󰤭")
                                color: ShellState.netType === "none" ? Theme.error : Theme.primary
                                font.family: Theme.mono; font.pixelSize: 14
                            }
                            Text {
                                text: (ShellState.isMuted ? "󰖁 " : "󰕾 ") + (ShellState.isMuted ? I18n.s.muteShort : `${ShellState.volPct}%`)
                                color: ShellState.isMuted ? Theme.error : Theme.fgOnSurface
                                font.family: Theme.mono; font.pixelSize: 11; font.bold: true
                            }
                            Text {
                                visible: ShellState.kbLayout !== ""
                                text: "󰌌 " + ShellState.kbLayout.toUpperCase()
                                color: Theme.fgOnSurfaceVariant
                                font.family: Theme.mono; font.pixelSize: 11; font.bold: true
                            }
                        }
                    }
                }

                Item {
                    id: centerWrap
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 80, 420)
                    height: lockCol.implicitHeight
                    opacity: surf.visProg
                    scale: 0.92 + 0.08 * surf.visProg

                    property real shakeX: 0
                    transform: Translate {
                        x: centerWrap.shakeX
                        y: (1.0 - surf.visProg) * 24
                    }

                    SequentialAnimation {
                        id: shakeAnim
                        NumberAnimation { target: centerWrap; property: "shakeX"; to: -16; duration: Motion.dur(45); easing.type: Easing.OutQuad }
                        NumberAnimation { target: centerWrap; property: "shakeX"; to:  16; duration: Motion.dur(55); easing.type: Easing.InOutQuad }
                        NumberAnimation { target: centerWrap; property: "shakeX"; to: -11; duration: Motion.dur(50); easing.type: Easing.InOutQuad }
                        NumberAnimation { target: centerWrap; property: "shakeX"; to:   8; duration: Motion.dur(45); easing.type: Easing.InOutQuad }
                        NumberAnimation { target: centerWrap; property: "shakeX"; to:   0; duration: Motion.dur(45); easing.type: Easing.OutQuad }
                    }

                    ColumnLayout {
                        id: lockCol
                        anchors.fill: parent
                        spacing: 14

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: I18n.formatTime(ShellState.now, "HH:mm")
                            color: Theme.fgOnSurface
                            font.family: Theme.mono
                            font.pixelSize: 72
                            font.bold: true
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: I18n.formatDate(ShellState.now, I18n.s.dateLong)
                            color: Theme.fgOnSurfaceVariant
                            font.family: Theme.font
                            font.pixelSize: Theme.type.titleMedium.size
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: 8
                            spacing: 8
                            Text {
                                text: "󰀄"
                                color: Theme.primary
                                font.family: Theme.mono
                                font.pixelSize: 16
                            }
                            Text {
                                text: Quickshell.env("USER") || I18n.s.user
                                color: Theme.fgOnSurface
                                font.family: Theme.mono
                                font.pixelSize: Theme.type.bodyLarge.size
                                font.bold: true
                            }
                        }

                        M3TextField {
                            id: pw
                            Layout.fillWidth: true
                            Layout.topMargin: 4
                            placeholder: root.promptReady ? I18n.s.enterPassword : I18n.s.authenticating
                            leadingIcon: "󰌾"
                            echoMode: TextInput.Password
                            invalid: root.authError !== ""
                            enabled: root.promptReady && !root.authBusy && !root.unlocking
                            onAccepted: root.submit(pw.text)
                        }

                        Text {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignHCenter
                            visible: root.authError !== ""
                            text: root.authError
                            color: Theme.error
                            font.family: Theme.font
                            font.pixelSize: Theme.type.bodySmall.size
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                        }

                        M3Button {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.fillWidth: true
                            text: I18n.s.unlock
                            icon: "󰍁"
                            enabled: root.promptReady && !root.authBusy && !root.unlocking && pw.text.length > 0
                            onClicked: root.submit(pw.text)
                        }

                        Rectangle {
                            visible: Config.lockShowMedia && ShellState.activePlayer !== null && ShellState.activePlayer.trackTitle !== ""
                            Layout.fillWidth: true
                            Layout.topMargin: 8
                            implicitHeight: 58
                            radius: Theme.shapeL
                            color: Theme.surfaceContainer
                            border.width: 1; border.color: Theme.outlineVariant

                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 12; spacing: 10
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 1
                                    Text {
                                        Layout.fillWidth: true
                                        text: ShellState.activePlayer ? ShellState.activePlayer.trackTitle : ""
                                        color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; font.bold: true
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: ShellState.activePlayer ? (ShellState.activePlayer.trackArtist || "") : ""
                                        color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10
                                        elide: Text.ElideRight
                                    }
                                }
                                Text {
                                    text: "󰒮"; color: Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 15
                                    MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoPrevious) ShellState.activePlayer.previous() }
                                }
                                Rectangle {
                                    implicitWidth: 34; implicitHeight: 34; radius: 17; color: Theme.primaryContainer
                                    Text {
                                        anchors.centerIn: parent
                                        text: (ShellState.activePlayer && ShellState.activePlayer.isPlaying) ? "󰏤" : "󰐊"
                                        color: Theme.fgOnPrimaryContainer; font.family: Theme.mono; font.pixelSize: 15
                                    }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canTogglePlaying) ShellState.activePlayer.togglePlaying() }
                                }
                                Text {
                                    text: "󰒭"; color: Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 15
                                    MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoNext) ShellState.activePlayer.next() }
                                }
                            }
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: I18n.s.locked
                            color: Theme.fgOnSurfaceVariant
                            font.family: Theme.font
                            font.pixelSize: Theme.type.labelSmall.size
                        }
                    }
                }

                Connections {
                    target: root
                    function onPromptReadyChanged() {
                        if (root.promptReady) pw.input.forceActiveFocus();
                    }
                    function onAttemptChanged() {
                        pw.text = "";
                        if (Config.animationsEnabled) shakeAnim.restart();
                        pw.input.forceActiveFocus();
                    }
                }
            }
        }
    }

    PamContext {
        id: pam
        config: "login"

        onResponseRequiredChanged: {
            if (pam.responseRequired) {
                root.promptReady = true;
                root.authBusy = false;
            }
        }

        onCompleted: (result) => {
            if (result === PamResult.Success) {
                root.unlockedNow();
            } else {
                root.authError = I18n.s.wrongPassword;
                root.authBusy = false;
                root.promptReady = true;
                root.attempt++;
                restartTimer.restart();
            }
        }

        onError: (err) => {
            root.authError = I18n.s.error;
            root.authBusy = false;
            root.promptReady = true;
            restartTimer.restart();
        }

        onMessageChanged: {
            if (pam.messageIsError && pam.message && pam.message.length > 0)
                root.authError = pam.message;
        }
    }

    Timer {
        id: restartTimer
        interval: 400
        repeat: false
        onTriggered: {
            root.authBusy = true;
            if (!pam.active) pam.start();
        }
    }

    Component.onCompleted: if (ShellState.lockRequested) begin()
}
