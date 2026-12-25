import Quickshell.Services.Mpris
import Quickshell.Widgets
import QtQuick
import QtQuick.Shapes

Rectangle {
    id: root

    readonly property bool showTitles: AbyssSettings.lockShowMediaTitles
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property string art: player && player.trackArtUrl.startsWith("file://") ? player.trackArtUrl : ""

    visible: player !== null && AbyssSettings.lockShowMedia
    width: row.width + 36
    height: 132
    radius: 18
    color: Theme.capsule

    component Button: Rectangle {
        id: button
        property string icon: ""
        signal pressed()

        width: 57
        height: 57
        radius: 29
        color: area.containsMouse ? Theme.track : "transparent"
        opacity: enabled ? 1 : 0.3

        Shape {
            anchors.centerIn: parent
            width: 24
            height: 24
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: "transparent"
                scale: Qt.size(1.5, 1.5)
                fillColor: Theme.text
                PathSvg { path: button.icon }
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.pressed()
        }
    }

    Row {
        id: row
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        ClippingRectangle {
            width: 96
            height: 96
            radius: root.radius
            color: Theme.track

            Image {
                anchors.fill: parent
                source: root.art
                sourceSize: Qt.size(192, 192)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Text {
                visible: root.showTitles
                width: 270
                text: root.player ? root.player.trackTitle + " · " + root.player.trackArtist : ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.text
                font.pixelSize: 20
            }

            Row {
                spacing: 6

                Button {
                    icon: "M14 2 L6 8 L14 14 Z M2 2 H5 V14 H2 Z"
                    enabled: root.player !== null && root.player.canGoPrevious
                    onPressed: root.player.previous()
                }

                Button {
                    icon: root.player && root.player.isPlaying ? "M3 2 H6 V14 H3 Z M10 2 H13 V14 H10 Z" : "M4 2 L14 8 L4 14 Z"
                    enabled: root.player !== null && root.player.canTogglePlaying
                    onPressed: root.player.togglePlaying()
                }

                Button {
                    icon: "M2 2 L10 8 L2 14 Z M11 2 H14 V14 H11 Z"
                    enabled: root.player !== null && root.player.canGoNext
                    onPressed: root.player.next()
                }
            }
        }
    }
}
