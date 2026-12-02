import QtQuick

ShaderEffect {
    property variant source
    property real fadeWidth: 24
    property real curve: 1.4
    property real cornerRadius: 24
    property vector2d cardSize: Qt.vector2d(width, height)

    fragmentShader: Qt.resolvedUrl("shaders/cardmask.frag.qsb")
}