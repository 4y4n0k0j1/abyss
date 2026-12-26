import QtQuick

ListView {
    id: list

    clip: true
    spacing: 6
    boundsBehavior: Flickable.StopAtBounds

    delegate: Rectangle {
        id: entry
        required property var modelData
        width: list.width
        height: lines.implicitHeight + 16
        radius: 10
        color: Theme.capsule

        Column {
            id: lines
            x: 8
            y: 8
            width: parent.width - 16

            Text {
                width: parent.width
                text: Qt.formatTime(new Date(entry.modelData.time), "HH:mm") + "  " + entry.modelData.app + " · " + entry.modelData.summary
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.text
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: entry.modelData.body
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                color: Theme.text
                font.pixelSize: 12
            }
        }
    }
}
