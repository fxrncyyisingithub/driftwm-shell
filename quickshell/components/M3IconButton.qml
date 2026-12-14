import QtQuick
import ".."

// Material 3 icon button. Variants: standard | filled | tonal | outlined.
Item {
    id: root

    property string icon: ""
    property string variant: "standard"
    property string size: "md"        // sm | md | lg
    property bool enabled: true
    property bool toggle: false
    property bool checked: false
    signal clicked()

    readonly property int _size: size === "sm" ? 36 : (size === "lg" ? 48 : 40)
    readonly property real _fs: size === "sm" ? 18 : (size === "lg" ? 24 : 20)

    readonly property color _bg: {
        if (!enabled) return "transparent";
        if (variant === "filled") return checked ? Theme.primaryContainer : Theme.primary;
        if (variant === "tonal") return checked ? Theme.primaryContainer : Theme.secondaryContainer;
        if (variant === "outlined") return "transparent";
        return "transparent";
    }
    readonly property color _fg: {
        if (!enabled) return Qt.rgba(Theme.fgOnSurface.r, Theme.fgOnSurface.g, Theme.fgOnSurface.b, Theme.stateDisabled);
        if (variant === "filled") return checked ? Theme.fgOnPrimaryContainer : Theme.onPrimary;
        if (variant === "tonal") return checked ? Theme.fgOnPrimaryContainer : Theme.onSecondaryContainer;
        return Theme.primary;
    }

    implicitWidth: root._size
    implicitHeight: root._size

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: Theme.shapeFull
        color: root._bg
        border.width: root.variant === "outlined" ? 1 : 0
        border.color: Theme.outline
        Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.short3 } }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: root._fg
            opacity: mouse.containsMouse ? (mouse.pressed ? Theme.statePressed : Theme.stateHover) : 0
            Behavior on opacity { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short2 } }
        }

        M3Ripple { anchors.fill: parent; color: root._fg }

        Text {
            anchors.centerIn: parent
            text: root.icon
            color: root._fg
            font.family: Theme.font
            font.pixelSize: root._fs
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            enabled: root.enabled
            onClicked: {
                if (root.toggle) root.checked = !root.checked;
                root.clicked();
            }
        }
    }
}
