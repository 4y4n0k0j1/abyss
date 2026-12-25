import QtQuick
import QtQuick.Layouts

PopupFrame {
    id: popup

    property bool armed: false
    signal picked()

    onOpenedChanged: {
        armed = false
        if (opened)
            AbyssClipboard.refresh()
    }
    Component.onCompleted: AbyssClipboard.refresh()

    component Action: Text {
        id: action
        signal pressed()
        color: Theme.muted
        font.pixelSize: 12

        MouseArea {
            anchors.fill: parent
            anchors.margins: -5
            cursorShape: Qt.PointingHandCursor
            onClicked: action.pressed()
        }
    }

    RowLayout {
        Text {
            Layout.fillWidth: true
            text: "Clipboard"
            color: Theme.text
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Action {
            text: popup.armed ? "Click again to clear" : "Clear"
            color: Theme.danger
            onPressed: {
                if (popup.armed)
                    AbyssClipboard.run("wipe")
                popup.armed = !popup.armed
            }
        }
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(40, Math.min(320, contentHeight))
        clip: true
        spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        model: popup.visible ? AbyssClipboard.items : []

        delegate: Rectangle {
            id: entry
            required property var modelData
            width: list.width
            height: modelData.image ? 72 : 44
            radius: 10
            color: Theme.capsule

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    AbyssClipboard.copy(entry.modelData)
                    popup.picked()
                }
            }

            Image {
                visible: entry.modelData.image
                x: 8
                y: 6
                width: 90
                height: 60
                source: !entry.modelData.image ? "" : "file://" + (entry.modelData.pinned ? AbyssClipboard.pinDir : AbyssClipboard.thumbDir) + "/" + entry.modelData.id
                sourceSize.width: 180
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                cache: false
            }

            Text {
                visible: !entry.modelData.image
                anchors.left: parent.left
                anchors.right: buttons.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 8
                text: entry.modelData.text
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.text
                font.pixelSize: 12
            }

            Row {
                id: buttons
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12

                Action {
                    text: entry.modelData.pinned ? "Unpin" : "Pin"
                    color: entry.modelData.pinned ? Theme.accent : Theme.muted
                    onPressed: AbyssClipboard.run(entry.modelData.pinned ? "unpin" : "pin", entry.modelData.id)
                }

                Action {
                    visible: !entry.modelData.pinned
                    text: "✕"
                    onPressed: AbyssClipboard.run("delete", entry.modelData.id)
                }
            }
        }
    }

    Text {
        visible: AbyssClipboard.items.length === 0
        text: "Nothing copied yet"
        color: Theme.muted
        font.pixelSize: 12
    }
}
