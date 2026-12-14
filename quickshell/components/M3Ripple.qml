import QtQuick
import ".."

// Material 3 state-layer ripple. Call burst(x, y) on press.
Item {
    id: root
    clip: true

    property color color: Theme.fgOnSurface
    property real attack: 0.14

    function burst(px, py) {
        const dx = Math.max(px, width - px);
        const dy = Math.max(py, height - py);
        const r = Math.sqrt(dx * dx + dy * dy);
        wave.width = r * 2;
        wave.height = r * 2;
        wave.x = px - r;
        wave.y = py - r;
        anim.restart();
    }

    Rectangle {
        id: wave
        radius: width / 2
        color: root.color
        opacity: 0
        scale: 0.25
    }

    ParallelAnimation {
        id: anim
        NumberAnimation {
            target: wave; property: "scale"
            from: 0.25; to: 1.0
            duration: Motion.medium2
            easing.type: Motion.emphasizedDecelerate
        }
        SequentialAnimation {
            NumberAnimation {
                target: wave; property: "opacity"
                from: root.attack; to: root.attack * 0.6
                duration: Motion.short3
            }
            NumberAnimation {
                target: wave; property: "opacity"
                to: 0
                duration: Motion.medium1
            }
        }
    }
}
