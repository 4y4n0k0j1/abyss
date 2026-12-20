import QtQuick

Item {
    id: root

    property string text: ""
    property string hint: ""

    // transparent body with a black AMOLED outline
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.rgba(0, 0, 0, 0.25)
        border.width: 2
        border.color: "black"
    }

    // a faint violet line just inside, so the black outline can be seen on dark backgrounds
    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: height / 2
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(0.7, 0.42, 1, 0.3)
    }

    Text {
        id: typed
        anchors.left: parent.left
        anchors.leftMargin: 22
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, parent.width * 0.55)
        elide: Text.ElideLeft
        text: root.text
        color: Theme.text
        font.pixelSize: 18
    }

    Text {
        anchors.left: typed.left
        anchors.verticalCenter: parent.verticalCenter
        visible: root.text === ""
        text: "Type to search"
        color: Theme.muted
        font.pixelSize: 18
        opacity: 0.6
    }

    // blinking caret, it only runs while the bar is on screen
    Rectangle {
        id: caret
        anchors.left: typed.right
        anchors.leftMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        width: 2
        height: 22
        radius: 1
        color: Theme.text

        SequentialAnimation on opacity {
            running: root.visible
            loops: Animation.Infinite
            NumberAnimation { to: 0; duration: 500 }
            NumberAnimation { to: 1; duration: 500 }
        }
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 22
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.35
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        text: root.hint
        color: Theme.muted
        font.pixelSize: 15
    }
}
