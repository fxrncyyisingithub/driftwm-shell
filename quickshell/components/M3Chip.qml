import QtQuick
import ".."

// Material 3 chip. Variants: assist | filter | input.
Item {
    id: root

    property string text: ""
    property string icon: ""
    property string variant: "filter"   // assist | filter | input
    property bool selected: false
    property bool enabled: true
    signal clicked()

    implicitHeight: 32
    implicitWidth: chipRow.implicitWidth + 24
    opacity: enabled ? 1.0 : 0.5

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: Theme.shapeS
        color: root.selected ? Theme.secondaryContainer
                             : (root.variant === "assist" ? Theme.surfaceLow : "transparent")
        border.width: root.selected ? 0 : 1
        border.color: Theme.outline
        Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.short3 } }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: root.selected ? Theme.fgOnSecondaryContainer : Theme.primary
            opacity: mouse.containsMouse ? (mouse.pressed ? Theme.statePressed : Theme.stateHover) : 0
            Behavior on opacity { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short2 } }
        }

        Row {
            id: chipRow
            anchors.centerIn: parent
            spacing: 6

            Text {
                visible: root.icon !== ""
                text: root.icon
                color: root.selected ? Theme.fgOnSecondaryContainer : Theme.primary
                font.family: Theme.font
                font.pixelSize: 16
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: root.text
                color: root.selected ? Theme.fgOnSecondaryContainer : Theme.fgOnSurface
                font.family: Theme.font
                font.pixelSize: Theme.type.labelLarge.size
                font.weight: Theme.type.labelLarge.weight
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                visible: root.selected && root.variant === "filter"
                text: "✓"
                color: Theme.fgOnSecondaryContainer
                font.family: Theme.font
                font.pixelSize: 14
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            enabled: root.enabled
            onClicked: root.clicked()
        }
    }
}
