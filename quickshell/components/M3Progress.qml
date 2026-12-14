import QtQuick
import ".."

// Material 3 progress indicator. Variants: linear | circular.
Item {
    id: root

    property string variant: "linear"    // linear | circular
    property real value: 0               // 0..1
    property bool indeterminate: false
    property color color: Theme.primary

    readonly property real _v: Math.max(0, Math.min(1, root.value))

    // ── Linear ──────────────────────────────────────────────────────────────
    Item {
        visible: root.variant === "linear"
        anchors.fill: parent
        implicitHeight: 4

        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 4
            radius: 2
            color: Qt.rgba(root.color.r, root.color.g, root.color.b, 0.2)
        }

        Rectangle {
            id: fill
            visible: !root.indeterminate
            anchors.verticalCenter: parent.verticalCenter
            width: root._v * track.width
            height: 4
            radius: 2
            color: root.color
            Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short3; easing.type: Motion.standard } }
        }

        Item {
            id: indet
            visible: root.indeterminate
            width: 40
            height: 4
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                anchors.fill: parent
                radius: 2
                color: root.color
            }

            NumberAnimation on x {
                running: root.indeterminate
                from: -indet.width
                to: track.width
                duration: Motion.long2
                loops: Animation.Infinite
            }
        }
    }

    // ── Circular ────────────────────────────────────────────────────────────
    Canvas {
        id: ring
        visible: root.variant === "circular"
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        property real spinAngle: 0
        rotation: spinAngle - 90

        property real sweep: root.indeterminate ? 0.75 : root._v

        onSweepChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const c = width / 2;
            const r = c - 3;
            ctx.lineWidth = 4;
            ctx.lineCap = "round";

            ctx.beginPath();
            ctx.strokeStyle = Qt.rgba(root.color.r, root.color.g, root.color.b, 0.2);
            ctx.arc(c, c, r, 0, Math.PI * 2);
            ctx.stroke();

            ctx.beginPath();
            ctx.strokeStyle = root.color;
            ctx.arc(c, c, r, 0, Math.PI * 2 * Math.max(0.001, sweep));
            ctx.stroke();
        }

        RotationAnimation on spinAngle {
            running: root.indeterminate && root.variant === "circular"
            from: 0; to: 360
            duration: Motion.long3
            loops: Animation.Infinite
        }
    }
}
