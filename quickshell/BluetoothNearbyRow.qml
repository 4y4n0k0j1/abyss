import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property var modelData
    height: 28

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: mouse.containsMouse ? Theme.capsule : "transparent"
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        spacing: 8

        StatusIcon {
            name: AbyssBluetooth.iconFor(root.modelData ? root.modelData.icon : "")
            color: Theme.muted
            size: 16
        }

        Text {
            Layout.fillWidth: true
            text: root.modelData ? root.modelData.deviceName : ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.text
            font.pixelSize: 13
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: AbyssPairing.start(root.modelData)
    }
}
