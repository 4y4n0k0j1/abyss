import QtQuick
import QtQuick.Layouts

Item {
    id: root

    default property alias content: body.data
    property bool shown: true
    property bool urgent: false
    property bool clickable: false
    property real pulse: 1
    readonly property bool hovered: hover.hovered

    signal clicked(var mouse)

    visible: shown
    height: body.implicitHeight + 28
    transformOrigin: Item.BottomRight
    transform: Translate { id: slide }

    onShownChanged: if (shown) pop.restart()
    Component.onCompleted: if (shown) pop.start()

    ParallelAnimation {
        id: pop
        NumberAnimation { target: root; property: "scale"; from: 0.85; to: 1; duration: 280; easing.type: Easing.OutBack }
        NumberAnimation { target: root; property: "opacity"; from: 0; to: 1; duration: 180 }
        NumberAnimation { target: slide; property: "x"; from: 40; to: 0; duration: 280; easing.type: Easing.OutCubic }
    }

    SequentialAnimation on pulse {
        running: root.urgent && root.shown
        loops: Animation.Infinite
        NumberAnimation { from: 1; to: 0.25; duration: 600; easing.type: Easing.InOutSine }
        NumberAnimation { from: 0.25; to: 1; duration: 600; easing.type: Easing.InOutSine }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Qt.rgba(0, 0, 0, 0.88)
        border.width: root.urgent ? 2 : 1
        border.color: root.urgent ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, root.pulse) : Theme.capsule
    }

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        enabled: root.clickable
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => root.clicked(mouse)
    }

    ColumnLayout {
        id: body
        anchors.fill: parent
        anchors.margins: 14
        spacing: 8
    }
}
