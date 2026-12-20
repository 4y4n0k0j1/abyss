import QtQuick

Text {
    id: root

    // start and end points in stage coordinates, set by whoever creates the letter
    property real fromX: 0
    property real fromY: 0
    property real toX: 0
    property real toY: 0
    property real spin: 120
    property int travelMs: 700

    signal landed()
    signal gone()

    color: "black"
    style: Text.Outline
    styleColor: AbyssOrb.rimColor
    font.pixelSize: 44
    font.weight: Font.Bold
    transformOrigin: Item.Center

    x: fromX - width / 2
    y: fromY - height / 2
    opacity: 0
    scale: 0.4

    SequentialAnimation {
        running: true

        // pops into view where it starts
        ParallelAnimation {
            NumberAnimation { target: root; property: "opacity"; to: 1; duration: 140 }
            NumberAnimation { target: root; property: "scale"; to: 1; duration: 140; easing.type: Easing.OutBack }
        }

        // then is sucked into the orb, slow at first and faster at the end
        ParallelAnimation {
            NumberAnimation { target: root; property: "x"; to: root.toX - root.width / 2; duration: root.travelMs; easing.type: Easing.InCubic }
            NumberAnimation { target: root; property: "y"; to: root.toY - root.height / 2; duration: root.travelMs; easing.type: Easing.InCubic }
            NumberAnimation { target: root; property: "rotation"; to: root.spin; duration: root.travelMs; easing.type: Easing.InCubic }
            NumberAnimation { target: root; property: "scale"; to: 0.15; duration: root.travelMs; easing.type: Easing.InCubic }
            SequentialAnimation {
                PauseAnimation { duration: Math.round(root.travelMs * 0.7) }
                NumberAnimation { target: root; property: "opacity"; to: 0; duration: Math.round(root.travelMs * 0.3) }
            }
        }

        ScriptAction {
            script: {
                root.landed()
                root.gone()
                root.destroy()
            }
        }
    }
}
