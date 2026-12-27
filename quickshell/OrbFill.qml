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

    SequentialAnimation {
        loops: Animation.Infinite
        running: root.active

        PauseAnimation { duration: 5000 }
        NumberAnimation { target: root; property: "move"; to: 0; duration: 1400; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 700 }
        NumberAnimation { target: root; property: "eyes"; to: 1; duration: 900 }
        NumberAnimation { target: root; property: "blink"; to: 1; duration: 700; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 1500 }
        NumberAnimation { target: root; property: "blink"; to: 0; duration: 160 }
        NumberAnimation { target: root; property: "blink"; to: 1; duration: 220 }
        PauseAnimation { duration: 1200 }
        NumberAnimation { target: root; property: "blink"; to: 0; duration: 650; easing.type: Easing.InCubic }
        PauseAnimation { duration: 350 }
        NumberAnimation { target: root; property: "eyes"; to: 0; duration: 700 }
        PauseAnimation { duration: 600 }
        NumberAnimation { target: root; property: "move"; to: 1; duration: 1600; easing.type: Easing.InCubic }
    }

    // leaving fill mode puts the cycle back at its start
    onActiveChanged: {
        if (!active) {
            move = 1
            eyes = 0
            blink = 0
        }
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

    // the pair of eyes, k is screen pixels per picture pixel and the left eye is 34 percent of the screen wide
    Item {
        id: pair

        readonly property real k: root.width * 0.34 / 1061
        readonly property real gap: root.width * 0.235
        readonly property real midY: root.height * 0.46

        OrbEye {
            picture: "assets/hd-eye-left.png"
            width: 1061 * pair.k
            height: 509 * pair.k
            x: root.width / 2 - pair.gap - 524.6 * pair.k
            y: pair.midY - 263.9 * pair.k
            visible: root.eyes > 0.01
            opacity: root.eyes
            openAmt: root.blink
            tilt: 0.2489
            halfW: 484
            halfH: 189
            eyeC: Qt.point(524.6, 263.9)
            seam: Qt.lighter(glow, 1.15)
            glow: root.pick(AbyssSettings.orbEyeLeftColor, "#8f5bff")
        }

        OrbEye {
            picture: "assets/hd-eye-right.png"
            width: 1028 * pair.k
            height: 508 * pair.k
            x: root.width / 2 + pair.gap - 518.3 * pair.k
            y: pair.midY - 280.1 * pair.k
            visible: root.eyes > 0.01
            opacity: root.eyes
            openAmt: root.blinkRight
            tilt: -0.2587
            halfW: 482
            halfH: 188
            eyeC: Qt.point(518.3, 280.1)
            seam: Qt.lighter(glow, 1.15)
            glow: root.pick(AbyssSettings.orbEyeRightColor, "#ff3b3b")
        }
    }
}
