import Quickshell
import Quickshell.Wayland
import QtQuick

ShellRoot {
    PanelWindow {
        id: win
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        color: "black"

        property int level: 1
        property real amoled: 1
        property bool testing: true
        property real clock: 0
        property real spent: 0
        property int frames: 0
        property real baseFps: 0
        property string note: "testing"

        function judge(fps) {
            console.log("level", level, "fps", fps.toFixed(1))
            if (level === 1)
                baseFps = fps
            const smooth = fps >= baseFps * 0.93
            if (smooth && level < 6) {
                level++
                return
            }
            if (!smooth)
                level = Math.max(1, level - 1)
            testing = false
            note = "best smooth level: " + level
            console.log(note)
        }

        FrameAnimation {
            running: true
            onTriggered: {
                win.clock = (win.clock + frameTime) % 600
                if (!win.testing)
                    return
                win.spent += frameTime
                // the first second after a change is warm up, not measured
                if (win.spent > 1)
                    win.frames++
                if (win.spent >= 5) {
                    win.judge(win.frames / (win.spent - 1))
                    win.spent = 0
                    win.frames = 0
                }
            }
        }

        ShaderEffect {
            anchors.centerIn: parent
            width: Math.min(parent.width, Math.round(parent.height * 502 / 307))
            height: Math.round(width * 307 / 502)
            property real time: win.clock
            readonly property real turn: Math.PI * 2 / 600
            id: fx
            property real spin: Math.PI / 4
            readonly property bool over: hover.hovered
                && Math.abs(hover.point.position.x / width - 0.523) < 0.22
                && Math.abs(hover.point.position.y / height - 0.55) < 0.3
            property real flatten: over ? 1 : 0
            Behavior on flatten {
                NumberAnimation { duration: 600; easing.type: Easing.InOutCubic }
            }
            readonly property real square: Math.round(spin / (Math.PI / 2)) * Math.PI / 2
            property real yaw: spin + (square - spin) * flatten
            HoverHandler { id: hover }
            FrameAnimation {
                running: true
                onTriggered: if (!fx.over && fx.flatten === 0) fx.spin += frameTime * Math.PI * 2 / 40
            }
            property real quality: win.level
            property real scene: 1
            property vector4d view: Qt.vector4d(0, 0, 502, 307)
            property real amoled: win.amoled
            fragmentShader: "shaders/cube.frag.qsb"
        }

        Text {
            x: 16
            y: 16
            text: "level " + win.level + "  " + win.note
            color: "#777777"
            font.pixelSize: 14
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: event => event.button === Qt.RightButton ? win.amoled = 1 - win.amoled : Qt.quit()
        }
    }
}
