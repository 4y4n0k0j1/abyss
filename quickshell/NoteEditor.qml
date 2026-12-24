import QtQuick

Rectangle {
    id: root

    signal done()

    function focusInput() {
        input.text = AbyssNote.note
        input.forceActiveFocus()
    }

    implicitHeight: 40
    radius: 12
    color: Theme.capsule

    TextInput {
        id: input
        anchors.left: parent.left
        anchors.right: remove.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 12
        maximumLength: 120
        clip: true
        color: Theme.text
        font.pixelSize: 14
        onAccepted: {
            AbyssNote.save(text)
            root.done()
        }
        Keys.onEscapePressed: root.done()

        Text {
            visible: input.text === ""
            text: "Note to self, Enter saves"
            color: Theme.muted
            font: input.font
        }
    }

    Text {
        id: remove
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: "Delete"
        color: Theme.danger
        font.pixelSize: 12

        MouseArea {
            anchors.fill: parent
            anchors.margins: -8
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                input.text = ""
                AbyssNote.save("")
            }
        }
    }

    Connections {
        target: AbyssNote
        function onNoteChanged() { input.text = AbyssNote.note }
    }

    Component.onCompleted: input.text = AbyssNote.note
}
