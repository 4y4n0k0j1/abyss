import QtQuick

ShaderEffect {
    id: root

    // an invisible layer item, larger than this card by margin on every side
    property variant source
    property real margin: 48
    property real time: 0
    property real edgeWidth: 110
    property real flame: 0.6
    property real strength: 0.92
    property real curve: 1.6
    property real cornerRadius: 24
    property bool animate: true
    property vector2d cardSize: Qt.vector2d(width, height)

    fragmentShader: Qt.resolvedUrl("shaders/card.frag.qsb")

    // runs only while the card is on screen and restarts from zero each time, so the clock stays small
    NumberAnimation on time {
        from: 0
        to: 3600
        duration: 3600000
        loops: Animation.Infinite
        running: root.animate && root.visible
    }
}
