import QtQuick

Item {
    id: root

    // 0 to 1, how far the dark has spread, set by the window
    property real reveal: 0

    // radius of the orb in screen heights, where the spreading starts
    property real startR: 0.35

    // the cycle only runs once the screen is fully covered
    readonly property bool active: reveal > 0.95

    // cycle state, move 1 is drifting and 0 is frozen, blink 1 is eyes wide open
    property real move: 1
    property real eyes: 0
    property real blink: 0
    property real shapeTime: 0
    property real clock: 0

    // the right eye follows the left one a moment later
    property real blinkRight: blink
    Behavior on blinkRight { NumberAnimation { duration: 90 } }

    // continuous clock for the wobble of the front, every period in the shader divides 600
    NumberAnimation on clock {
        from: 0
        to: 600
        duration: 600000
        loops: Animation.Infinite
        running: root.reveal > 0
    }

    // the shapes only advance while move is above 0, so they stop and start smoothly
    FrameAnimation {
        running: root.reveal > 0
        onTriggered: root.shapeTime += frameTime * root.move
    }

    function pick(value, fallback) {
        return /^#[0-9a-fA-F]{6}$/.test(value) ? value : fallback
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.reveal > 0

        property real time: root.clock
        property real shapeTime: root.shapeTime
        property real reveal: root.reveal
        property real startR: root.startR
        property real aspect: width / Math.max(1, height)

        property color tint: root.pick(AbyssSettings.orbFillTint, AbyssOrb.auraColor)
        property color rimColor: root.pick(AbyssSettings.orbFillEdge, AbyssOrb.rimColor)

        // drawn into a smaller texture and scaled up, the dark is soft so little quality is lost
        layer.enabled: true
        layer.textureSize: Qt.size(Math.max(1, Math.round(width * AbyssOrb.fillQuality)), Math.max(1, Math.round(height * AbyssOrb.fillQuality)))
        layer.smooth: true

        fragmentShader: Qt.resolvedUrl("shaders/fill.frag.qsb")
    }

    Image {
        id: traces
        visible: false
        source: Qt.resolvedUrl("assets/circuit.png")
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.reveal > 0.6
        opacity: Math.max(0, (root.reveal - 0.6) / 0.4)

        property real time: root.clock
        property real aspect: width / Math.max(1, height)
        property real pathLength: Math.max(0.2, Math.min(3, AbyssSettings.cubePathLength))
        property color pathColor: root.pick(AbyssSettings.cubePathColor, "#1e90ff")
        property var circuit: traces

        fragmentShader: Qt.resolvedUrl("shaders/circuits.frag.qsb")
    }
}
