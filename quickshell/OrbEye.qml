import QtQuick
import QtQuick.Effects

ShaderEffect {
    id: root

    property url picture

    // 0 is closed and 1 is wide open, only the lids move
    property real openAmt: 1

    // geometry of this picture, measured in the picture's own pixels
    property real tilt: 0
    property real halfW: 400
    property real halfH: 180
    property point eyeC: Qt.point(0, 0)

    property color seam: "#b36bff"
    property color glow: "#b36bff"

    property size sizePx: Qt.size(img.implicitWidth, img.implicitHeight)
    property variant src: img

    Image {
        id: img
        source: root.picture
        visible: false
        asynchronous: true
        smooth: true
        mipmap: true
    }

    fragmentShader: Qt.resolvedUrl("shaders/lid.frag.qsb")

    // soft coloured glow that follows the shape of the open eye
    layer.enabled: visible
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: root.glow
        shadowBlur: 1.0
        shadowOpacity: 0.8
    }
}
