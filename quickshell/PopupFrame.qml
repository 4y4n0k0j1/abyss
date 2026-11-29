import QtQuick
import QtQuick.Layouts

Item {
    id: root

    // whatever a popup declares inside itself lands in this column
    default property alias content: column.data

    property bool opened: false
    readonly property bool hovered: hover.hovered

    width: AbyssSettings.popupWidth
    height: column.implicitHeight + 28

    opacity: opened ? 1 : 0
    visible: opacity > 0
    scale: opened ? 1 : 0.96
    transformOrigin: Item.Left

    Behavior on opacity {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Qt.rgba(0, 0, 0, 0.88)
        border.width: 1
        border.color: Theme.capsule
    }

    HoverHandler {
        id: hover
    }

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12
    }
}
