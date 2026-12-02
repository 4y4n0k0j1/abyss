import QtQuick

Item {
    id: root

    property string icon: ""
    property string label: ""
    property bool selected: false
    property bool armed: false
    property real size: 96

    signal activated()
    signal hovered()

    implicitWidth: size
    implicitHeight: size + 32

    Rectangle {
        id: tile
        width: root.size
        height: root.size
        radius: 20
        color: root.armed ? Qt.rgba(1, 0.3, 0.3, 0.28) : (root.selected ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.07))
        border.width: root.selected || root.armed ? 2 : 1
        border.color: root.armed ? Theme.danger : (root.selected ? Theme.accent : Theme.capsule)

        Behavior on color {
            ColorAnimation { duration: 120 }
        }

        AbyssIcon {
            anchors.centerIn: parent
            name: root.icon
            size: root.size * 0.45
            color: root.armed ? Theme.danger : Theme.text
        }
    }

    Text {
        anchors.top: tile.bottom
        anchors.topMargin: 10
        anchors.horizontalCenter: tile.horizontalCenter
        text: root.label
        color: root.armed ? Theme.danger : (root.selected ? Theme.text : Theme.muted)
        font.pixelSize: 14
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered()
        onClicked: root.activated()
    }
}