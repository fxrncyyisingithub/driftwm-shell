import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import QtQuick
import QtQuick.Layouts
import "../.."

// Native wlroots session lock with PAM authentication. Replaces swaylock.
Scope {
    id: root

    property string authError: ""
    property bool authBusy: false
    property bool promptReady: false
    property int attempt: 0

    function begin() {
        authError = "";
        authBusy = true;
        promptReady = false;
        if (!pam.active) pam.start();
    }

    function submit(pw) {
        if (!ShellState.lockRequested) return;
        authBusy = true;
        authError = "";
        if (!pam.active) { pam.start(); return; }
        if (pam.responseRequired) pam.respond(pw);
    }

    function unlockedNow() {
        authError = "";
        authBusy = false;
        promptReady = false;
        ShellState.lockRequested = false;
        lock.unlock();
    }

    WlSessionLock {
        id: lock
        locked: ShellState.lockRequested

        onLockedChanged: if (locked) root.begin()

        surface: Component {
            WlSessionLockSurface {
                color: Theme.bgBase

                Rectangle { anchors.fill: parent; color: Theme.bgBase }

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.12) }
                        GradientStop { position: 0.55; color: Qt.rgba(Theme.tertiary.r, Theme.tertiary.g, Theme.tertiary.b, 0.05) }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 80, 420)
                    spacing: 16

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: I18n.formatTime(ShellState.now, "HH:mm")
                        color: Theme.fgOnSurface
                        font.family: Theme.mono
                        font.pixelSize: Theme.type.displayLarge.size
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
                        Layout.topMargin: 12
                        spacing: 8
                        Text {
                            text: "󰀄"
                            color: Theme.primary
                            font.family: Theme.font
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
                        Layout.topMargin: 6
                        placeholder: root.promptReady ? I18n.s.enterPassword : I18n.s.authenticating
                        leadingIcon: "󰌾"
                        echoMode: TextInput.Password
                        invalid: root.authError !== ""
                        enabled: root.promptReady && !root.authBusy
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
                        enabled: root.promptReady && !root.authBusy && pw.text.length > 0
                        onClicked: root.submit(pw.text)
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: I18n.s.locked
                        color: Theme.fgOnSurfaceVariant
                        font.family: Theme.font
                        font.pixelSize: Theme.type.labelSmall.size
                    }
                }

                Connections {
                    target: root
                    function onPromptReadyChanged() {
                        if (root.promptReady) pw.input.forceActiveFocus();
                    }
                    function onAttemptChanged() {
                        pw.text = "";
                        pw.input.forceActiveFocus();
                    }
                }

                Component.onCompleted: if (root.promptReady) pw.input.forceActiveFocus()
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
                root.authError = (result === PamResult.MaxTries) ? I18n.s.wrongPassword : I18n.s.wrongPassword;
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
