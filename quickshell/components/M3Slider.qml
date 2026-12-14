import QtQuick
import ".."

// Material 3 slider (continuous). value is in [from, to]; `moved` streams changes.
Item {
    id: root

    property real value: 0
    property real from: 0
    property real to: 1
    property bool enabled: true
    signal moved(real v)

    implicitHeight: 32

    readonly property real ratio: {
        const span = root.to - root.from;
        if (span === 0) return 0;
        return Math.max(0, Math.min(1, (root.value - root.from) / span));
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: 3
        color: root.enabled ? Theme.surfaceHigh : Qt.rgba(Theme.surfaceHigh.r, Theme.surfaceHigh.g, Theme.surfaceHigh.b, 0.5)

        Rectangle {
            width: root.ratio * track.width
            height: parent.height
            radius: 3
            color: root.enabled ? Theme.primary : Theme.outline
            Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short2; easing.type: Motion.standard } }
        }
    }

    Rectangle {
        id: handle
        width: 20
        height: 20
        radius: 10
        anchors.verticalCenter: parent.verticalCenter
        x: root.ratio * (parent.width - width)
        color: root.enabled ? Theme.primary : Theme.outline
        scale: mouse.pressed ? 1.15 : (mouse.containsMouse ? 1.05 : 1.0)
        Behavior on x { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short2; easing.type: Motion.standard } }
        Behavior on scale { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short2; easing.type: Motion.emphasized } }

        Rectangle {
            anchors.centerIn: parent
            width: 8; height: 8; radius: 4
            color: Theme.onPrimary
            opacity: 0.0
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        anchors.margins: -10
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        enabled: root.enabled

        function setFrom(px) {
            const r = Math.max(0, Math.min(1, (px - 10) / root.width));
            const v = root.from + r * (root.to - root.from);
            root.value = v;
            root.moved(v);
        }

        onPressed: (m) => setFrom(m.x)
        onPositionChanged: (m) => { if (pressed) setFrom(m.x); }
    }
}
