import QtQuick

Item {
    id: root

    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property real wheelStep: AbyssSettings.volumeStep / 100

    signal moved(real value)

    readonly property real fraction: maxValue > 0 ? Math.max(0, Math.min(1, value / maxValue)) : 0

    implicitHeight: 22

    function setFromX(x) {
        const f = Math.max(0, Math.min(1, (x - handle.width / 2) / (width - handle.width)))
        moved(f * maxValue)
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: 3
        color: Theme.track

        Rectangle {
            width: handle.x + handle.width / 2
            height: parent.height
            radius: parent.radius
            color: root.muted ? Theme.muted : Theme.accent
        }
    }

    Rectangle {
        id: handle
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: Theme.text
        x: (root.width - width) * root.fraction
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onPressed: function (mouse) {
            root.setFromX(mouse.x)
        }

        onPositionChanged: function (mouse) {
            if (pressed)
                root.setFromX(mouse.x)
        }

        onWheel: function (wheel) {
            root.moved(root.value + wheel.angleDelta.y / 120 * root.wheelStep)
        }
    }
}
