import QtQuick

Rectangle {
    readonly property var keys: Object.keys(AbyssUsb.trusted)

    visible: AbyssSettings.usbSentry && keys.length > 0
    implicitHeight: column.implicitHeight + 24
    radius: 18
    color: Theme.capsule

    Column {
        id: column
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 8

        Text {
            text: "Trusted USB devices"
            color: Theme.muted
            font.pixelSize: 13
        }

        ListView {
            id: view
            width: parent.width
            height: Math.min(contentHeight, 72)
            clip: true
            spacing: 6
            model: keys

            delegate: Item {
                id: row
                required property string modelData
                width: view.width
                height: 18

                Text {
                    anchors.left: parent.left
                    anchors.right: forget.left
                    anchors.rightMargin: 8
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: AbyssUsb.trusted[row.modelData] || ""
                    color: Theme.text
                    font.pixelSize: 12
                }

                Text {
                    id: forget
                    anchors.right: parent.right
                    text: "Forget"
                    color: Theme.danger
                    font.pixelSize: 12

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: AbyssUsb.forget(row.modelData)
                    }
                }
            }
        }
    }
}
