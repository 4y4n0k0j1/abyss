import QtQuick

ShaderEffect {
    id: root

    property real time: 0
    property color auraColor: "#8a2be2"
    property color rimColor: "#b36bff"
    property real morph: 1
    property real speed: 1

    // the clock only runs while this is true, so a hidden orb costs nothing
    property bool animate: false

    // 600 seconds and then back to 0, the shader is built so the wrap is seamless
    NumberAnimation on time {
        from: 0
        to: 600
        duration: 600000
        loops: Animation.Infinite
        running: root.animate
    }

    fragmentShader: Qt.resolvedUrl("shaders/orb.frag.qsb")
}
