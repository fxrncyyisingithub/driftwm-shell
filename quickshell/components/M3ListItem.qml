import QtQuick
import ".."

// Material 3 list item: leading icon, headline, supporting text, trailing slot.
Item {
    id: root

    property string leadingIcon: ""
    property string headline: ""
    property string supporting: ""
    property string trailingText: ""
    property bool interactive: true
    signal clicked()

    implicitHeight: supporting !== "" ? 64 : 56
    implicitWidth: 280

    Rectangle {
        anchors.fill: parent
        radius: Theme.shapeS
        color: Theme.primary
        opacity: (root.interactive && mouse.containsMouse) ? (mouse.pressed ? Theme.statePressed : Theme.stateHover) : 0
        Behavior on opacity { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.short2 } }
    }

    Text {
        id: lead
        visible: root.leadingIcon !== ""
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: root.leadingIcon
        color: Theme.primary
        font.family: Theme.font
        font.pixelSize: 22
    }

    Column {
        anchors.left: lead.visible ? lead.right : parent.left
        anchors.leftMargin: lead.visible ? 16 : 16
        anchors.right: trail.visible ? trail.left : parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            width: parent.width
            text: root.headline
            color: Theme.fgOnSurface
            font.family: Theme.font
            font.pixelSize: Theme.type.bodyLarge.size
            elide: Text.ElideRight
        }
        Text {
            visible: root.supporting !== ""
            width: parent.width
            text: root.supporting
            color: Theme.fgOnSurfaceVariant
            font.family: Theme.font
            font.pixelSize: Theme.type.bodySmall.size
            elide: Text.ElideRight
        }
    }

    Text {
        id: trail
        visible: root.trailingText !== ""
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: root.trailingText
        color: Theme.fgOnSurfaceVariant
        font.family: Theme.mono
        font.pixelSize: Theme.type.labelMedium.size
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        enabled: root.interactive
        onClicked: root.clicked()
    }
}
