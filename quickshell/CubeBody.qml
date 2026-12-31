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
    property color pathColor: AbyssSettings.cubePathColor
    property var circuit: traces

    // pointer position as a fraction of this item, trailing slightly behind the mouse
    property real pointerX: 0.5
    property real pointerY: 0.5
    property real pointerOn: 0
    Behavior on pointerX { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    Behavior on pointerY { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    Behavior on pointerOn { NumberAnimation { duration: 250 } }
    property vector4d cursor: Qt.vector4d(view.x + pointerX * view.z, view.y + pointerY * view.w, pointerOn, 0)
    property real pathLength: Math.max(0.2, Math.min(3, AbyssSettings.cubePathLength))

    Image {
        id: traces
        visible: false
        source: Qt.resolvedUrl("assets/circuit.png")
    }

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
