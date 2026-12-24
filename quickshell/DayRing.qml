import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property date date: new Date()
    property int sunrise: -1
    property int sunset: -1

    readonly property real mid: width / 2
    readonly property real radius: mid - 30
    readonly property real progress: (date.getHours() * 60 + date.getMinutes()) / 1440

    implicitWidth: 360
    implicitHeight: 360

    function px(f, r) { return mid + r * Math.sin(f * 2 * Math.PI) }
    function py(f, r) { return mid - r * Math.cos(f * 2 * Math.PI) }

    function minutes(v) {
        return Number.isInteger(v) && v >= 0 && v < 1440 ? v : -1
    }

    FileView {
        id: sunFile
        path: Quickshell.env("HOME") + "/.cache/abyss/sun.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const d = JSON.parse(text())
                root.sunrise = root.minutes(d.sunrise)
                root.sunset = root.minutes(d.sunset)
            } catch (e) {
                console.warn("abyss ring: bad sun cache")
            }
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.track
            strokeWidth: 2
            fillColor: "transparent"
            PathAngleArc {
                centerX: root.mid; centerY: root.mid
                radiusX: root.radius; radiusY: root.radius
                startAngle: 0; sweepAngle: 360
            }
        }

        ShapePath {
            strokeColor: Theme.accent
            strokeWidth: 3
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.mid; centerY: root.mid
                radiusX: root.radius; radiusY: root.radius
                startAngle: -90; sweepAngle: 360 * root.progress
            }
        }
    }

    Rectangle {
        width: 18; height: 18; radius: 9
        x: root.px(root.progress, root.radius) - 9
        y: root.py(root.progress, root.radius) - 9
        color: Theme.accent
        opacity: 0.3
    }

    Rectangle {
        width: 8; height: 8; radius: 4
        x: root.px(root.progress, root.radius) - 4
        y: root.py(root.progress, root.radius) - 4
        color: "white"
    }

    AbyssIcon {
        visible: root.sunrise >= 0
        name: "weather-sunrise"
        color: "#ffb347"
        width: 22; height: 22
        x: Math.round(root.px(root.sunrise / 1440, root.radius + 20) - 11)
        y: Math.round(root.py(root.sunrise / 1440, root.radius + 20) - 11)
    }

    AbyssIcon {
        visible: root.sunset >= 0
        name: "weather-sunset"
        color: "#ff6b6b"
        width: 22; height: 22
        x: Math.round(root.px(root.sunset / 1440, root.radius + 20) - 11)
        y: Math.round(root.py(root.sunset / 1440, root.radius + 20) - 11)
    }
}
