import Quickshell
import QtQuick

Item {
    id: root

    property var apps: []
    property bool active: false

    signal chosen(var entry)

    readonly property int cellW: 136
    readonly property int cellH: 124
    readonly property int columns: Math.max(1, Math.floor(width / cellW))

    // a new search always starts at the top of the list
    Connections {
        target: AbyssOrb
        function onQueryChanged() {
            grid.positionViewAtBeginning()
        }
    }

    GridView {
        id: grid
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.columns * root.cellW
        height: parent.height
        clip: true
        enabled: root.active
        cellWidth: root.cellW
        cellHeight: root.cellH
        boundsBehavior: Flickable.StopAtBounds

        // empty while not in fill mode, so no delegates or icons exist for a hidden grid
        model: root.active ? root.apps : []

        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            readonly property bool best: AbyssOrb.query !== "" && index === 0
            readonly property string iconSource: Quickshell.iconPath(modelData.icon, true)

            width: root.cellW
            height: root.cellH

            Item {
                id: tile
                anchors.centerIn: parent
                width: root.cellW - 16
                height: root.cellH - 12
                scale: area.containsMouse ? 1.1 : (cell.best ? 1.05 : 1)
                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                // ring around the app that Enter would launch
                Rectangle {
                    anchors.centerIn: icon
                    width: 80
                    height: 80
                    radius: 40
                    color: "transparent"
                    border.width: 2
                    border.color: AbyssOrb.rimColor
                    opacity: cell.best ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }

                Image {
                    id: icon
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 10
                    width: 64
                    height: 64
                    source: root.active ? cell.iconSource : ""
                    sourceSize: Qt.size(128, 128)
                    asynchronous: true
                    smooth: true
                    visible: cell.iconSource !== "" && status !== Image.Error
                }

                // apps without an icon show their first letter
                Text {
                    anchors.centerIn: icon
                    visible: cell.iconSource === ""
                    text: cell.modelData.name.charAt(0).toUpperCase()
                    color: Theme.text
                    font.pixelSize: 36
                    font.weight: Font.DemiBold
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 82
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    text: cell.modelData.name
                    color: Theme.text
                    opacity: area.containsMouse ? 1 : 0.8
                    font.pixelSize: 13
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.chosen(cell.modelData)
                }
            }
        }
    }

    // thin scroll indicator on the right of the list
    Rectangle {
        visible: grid.visibleArea.heightRatio < 1
        x: grid.x + grid.width + 6
        y: grid.visibleArea.yPosition * grid.height
        width: 3
        height: Math.max(24, grid.visibleArea.heightRatio * grid.height)
        radius: 2
        color: Qt.rgba(0.7, 0.42, 1, 0.5)
    }
}
