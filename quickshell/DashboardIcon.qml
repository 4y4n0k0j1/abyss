import QtQuick

Item {
    id: root

    property real size: 20
    readonly property real tile: Math.round(size * 0.4)
    readonly property color tone: AbyssDashboard.open ? Theme.accent : (AbyssNotifications.dnd ? Theme.muted : Theme.text)

    implicitWidth: size
    implicitHeight: size
    scale: area.containsMouse ? 1.15 : 1

    Behavior on scale {
        NumberAnimation { duration: 120 }
    }

    Rectangle { x: 1; y: 1; width: root.tile; height: root.tile; radius: 2; color: root.tone }
    Rectangle { x: root.size - width - 1; y: 1; width: root.tile; height: root.tile; radius: width / 2; color: root.tone }
    Rectangle { x: 1; y: root.size - height - 1; width: root.tile; height: root.tile; radius: 2; color: root.tone }
    Rectangle { x: root.size - width - 1; y: root.size - height - 1; width: root.tile; height: root.tile; radius: 2; color: root.tone }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: AbyssDashboard.open = !AbyssDashboard.open
    }
}
