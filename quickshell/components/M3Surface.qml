import QtQuick
import ".."

// M3 surface/container. Children are placed inside a padded content layer.
Rectangle {
    id: root

    property string variant: "filled"   // filled | tonal | outlined | elevated
    property int padding: 16
    property int cornerRadius: Theme.shapeL
    property color accent: Theme.surfaceContainer

    default property alias content: inner.data

    radius: root.cornerRadius
    color: {
        switch (root.variant) {
        case "tonal":    return Theme.secondaryContainer;
        case "outlined": return Theme.surfaceLow;
        case "elevated": return Theme.surfaceContainer;
        default:         return Theme.surfaceLow;
        }
    }
    border.width: root.variant === "outlined" ? 1 : 0
    border.color: Theme.outlineVariant

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: root.padding
    }
}
