import QtQuick
import ".."

// Material 3 switch.
Item {
    id: root

    property bool checked: false
    property bool enabled: true
    signal toggled()

    implicitWidth: 52
    implicitHeight: 32
    opacity: enabled ? 1.0 : 0.5

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.primary : Theme.surfaceHigh
        border.width: root.checked ? 0 : 1
        border.color: Theme.outline
        Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.short3 } }
    }

    Rectangle {
        id: thumb
        x: root.checked ? track.width - width - 4 : 4
        width: root.checked ? 24 : 16
        height: root.checked ? 24 : 16
        radius: width / 2
        color: root.checked ? Theme.onPrimary : Theme.outline
        anchors.verticalCenter: parent.verticalCenter
        Behavior on x { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short4; easing.type: Motion.emphasized } }
        Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short4; easing.type: Motion.emphasized } }
        Behavior on height { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short4; easing.type: Motion.emphasized } }
        Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.short3 } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        enabled: root.enabled
        onClicked: {
            root.checked = !root.checked;
            root.toggled();
        }
    }
}
