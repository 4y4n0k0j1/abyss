import QtQuick

Item {
    id: root

    property real size: 20
    readonly property color tone: AbyssDashboard.open ? Theme.accent : (AbyssNotifications.dnd ? Theme.muted : Theme.text)

    implicitWidth: size
    implicitHeight: size
    scale: area.containsMouse ? 1.15 : 1

    Behavior on scale {
        NumberAnimation { duration: 120 }
    }

    AbyssIcon {
        anchors.fill: parent
        name: "sidebar"
        size: root.size
        color: root.tone
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: AbyssDashboard.open = !AbyssDashboard.open
    }
}
