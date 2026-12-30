import QtQuick

ShaderEffect {
    id: root

    property bool animate: false
    property bool flat: false

    property real time: 0
    property real spin: Math.PI / 4
    property real flatten: flat ? 1 : 0
    Behavior on flatten {
        NumberAnimation { duration: 600; easing.type: Easing.InOutCubic }
    }
    readonly property real square: Math.round(spin / (Math.PI / 2)) * Math.PI / 2
    property real yaw: spin + (square - spin) * flatten

    property real quality: 4
    property real scene: 0
    property real amoled: 1
    property vector4d view: Qt.vector4d(137.5, 34.7, 250, 250)

    // runs only while visible, so a hidden cube costs nothing
    FrameAnimation {
        running: root.animate
        onTriggered: {
            root.time = (root.time + frameTime) % 600
            if (!root.flat && root.flatten === 0)
                root.spin += frameTime * Math.PI * 2 / 40
        }
    }

    fragmentShader: Qt.resolvedUrl("shaders/cube.frag.qsb")
}
