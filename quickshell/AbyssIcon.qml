import QtQuick
import QtQuick.Effects

Item {
    id: root

    property string name: ""
    property color color: Theme.text
    property real size: 20
    // these carry their own colours, tinting would flatten them
    readonly property bool tint: !["cpu", "gpu", "disk", "fan", "mobo-temp", "ram"].includes(name)

    implicitWidth: size
    implicitHeight: size

    Behavior on color {
        ColorAnimation { duration: 250 }
    }

    Image {
        readonly property int px: Math.round(Math.min(root.width, root.height))

        // whole pixels only, a half pixel offset blurs every edge
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
        width: px
        height: px
        sourceSize: Qt.size(px, px)
        source: root.name !== "" && px > 0 ? Qt.resolvedUrl("icons/" + root.name + ".svg") : ""
        smooth: true
        layer.enabled: root.tint
        layer.effect: MultiEffect {
            colorization: 1.0
            colorizationColor: root.color
        }
    }
}
