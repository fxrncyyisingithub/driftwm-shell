import QtQuick
import ".."

// Material 3 button. Variants: filled | tonal | outlined | text | elevated.
// Optional toggle behaviour via `checked`.
Item {
    id: root

    property string text: ""
    property string icon: ""
    property string variant: "filled"
    property string size: "md"        // sm | md | lg
    property bool enabled: true
    property bool toggle: false
    property bool checked: false
    signal clicked()

    readonly property bool _sm: size === "sm"
    readonly property bool _lg: size === "lg"
    readonly property int _h: _sm ? 32 : (_lg ? 48 : 40)
    readonly property int _px: _sm ? 16 : 24
    readonly property real _fs: _sm ? Theme.type.labelMedium.size : Theme.type.labelLarge.size

    readonly property color _bg: {
        if (!enabled) return Theme.surfaceHigh;
        if (variant === "filled") return checked ? Theme.primaryContainer : Theme.primary;
        if (variant === "tonal") return checked ? Theme.primaryContainer : Theme.secondaryContainer;
        if (variant === "elevated") return Theme.surfaceContainer;
        return "transparent";
    }
    readonly property color _fg: {
        if (!enabled)
            return Qt.rgba(Theme.fgOnSurface.r, Theme.fgOnSurface.g, Theme.fgOnSurface.b, Theme.stateDisabled);
        if (variant === "filled") return checked ? Theme.fgOnPrimaryContainer : Theme.onPrimary;
        if (variant === "tonal") return checked ? Theme.fgOnPrimaryContainer : Theme.onSecondaryContainer;
        return Theme.primary;
    }

    implicitWidth: content.implicitWidth + root._px * 2
    implicitHeight: root._h
    opacity: enabled ? 1.0 : 0.92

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

        M3Ripple {
            anchors.fill: parent
            color: root._fg
        }

        Row {
            id: content
            anchors.centerIn: parent
            spacing: (root.icon !== "" && root.text !== "") ? 8 : 0

            Text {
                visible: root.icon !== ""
                text: root.icon
                color: root._fg
                font.family: Theme.font
                font.pixelSize: root._fs + (root._sm ? 2 : 4)
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                visible: root.text !== ""
                text: root.text
                color: root._fg
                font.family: Theme.font
                font.pixelSize: root._fs
                font.weight: Theme.type.labelLarge.weight
                font.letterSpacing: 0.1
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            enabled: root.enabled
            onClicked: (m) => {
                if (root.toggle) root.checked = !root.checked;
                root.clicked();
            }
        }
    }
}
