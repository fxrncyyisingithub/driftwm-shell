import QtQuick
import ".."

// Material 3 text field. Variants: outlined | filled.
Item {
    id: root

    property string placeholder: ""
    property string leadingIcon: ""
    property string trailingIcon: ""
    property string variant: "outlined"
    property bool readOnly: false
    property int echoMode: TextInput.Normal
    property alias text: input.text
    property alias input: input
    property bool invalid: false
    signal accepted()
    signal trailingClicked()

    implicitHeight: 56
    readonly property bool focused: input.activeFocus

    Rectangle {
        anchors.fill: parent
        radius: Theme.shapeXS
        color: root.variant === "filled" ? Theme.surfaceHigh : "transparent"
        border.width: 1
        border.color: root.invalid ? Theme.error : (root.focused ? Theme.primary : Theme.outlineVariant)
        Behavior on border.color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.short2 } }
    }

    Text {
        id: lead
        visible: root.leadingIcon !== ""
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: root.leadingIcon
        color: root.focused ? Theme.primary : Theme.fgOnSurfaceVariant
        font.family: Theme.font
        font.pixelSize: 20
    }

    Text {
        id: hint
        anchors.left: input.left
        anchors.right: input.right
        anchors.verticalCenter: parent.verticalCenter
        visible: input.text.length === 0
        text: root.placeholder
        color: Theme.fgOnSurfaceVariant
        font.family: Theme.font
        font.pixelSize: Theme.type.bodyLarge.size
        elide: Text.ElideRight
    }

    TextInput {
        id: input
        anchors.left: lead.visible ? lead.right : parent.left
        anchors.leftMargin: lead.visible ? 12 : 16
        anchors.right: trail.visible ? trail.left : parent.right
        anchors.rightMargin: trail.visible ? 8 : 16
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.fgOnSurface
        font.family: Theme.font
        font.pixelSize: Theme.type.bodyLarge.size
        selectionColor: Theme.primary
        selectedTextColor: Theme.onPrimary
        readOnly: root.readOnly
        echoMode: root.echoMode
        clip: true
        onAccepted: root.accepted()
    }

    Text {
        id: trail
        visible: root.trailingIcon !== ""
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: root.trailingIcon
        color: trailArea.containsMouse ? Theme.primary : Theme.fgOnSurfaceVariant
        font.family: Theme.font
        font.pixelSize: 20

        MouseArea {
            id: trailArea
            anchors.fill: parent
            anchors.margins: -8
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.trailingClicked()
        }
    }
}
