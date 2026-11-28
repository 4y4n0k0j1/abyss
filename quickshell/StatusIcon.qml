import QtQuick

Item {
    id: root

    property string name: ""
    property color color: Theme.text
    property real size: 20

    signal clicked()
    signal middleClicked()
    signal wheeled(real steps)

    implicitWidth: size
    implicitHeight: size

    AbyssIcon {
        anchors.fill: parent
        name: root.name
        color: root.color
        size: root.size
        scale: area.containsMouse ? 1.15 : 1.0

        Behavior on scale {
            NumberAnimation {
                duration: 120
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        // a few pixels bigger than the icon so it is easy to hit
        anchors.margins: -4
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor

        onClicked: function (mouse) {
            if (mouse.button === Qt.MiddleButton)
                root.middleClicked()
            else
                root.clicked()
        }

        onWheel: function (wheel) {
            root.wheeled(wheel.angleDelta.y / 120)
        }
    }
}
