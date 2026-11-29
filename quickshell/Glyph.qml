import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property string kind: "check"
    property color color: Theme.text
    property real size: 14

    implicitWidth: size
    implicitHeight: size

    // drawn on a 24 by 24 grid and scaled to size
    readonly property var paths: ({
        check: "M 5 12.5 L 10 17.5 L 19 7",
        close: "M 6 6 L 18 18 M 18 6 L 6 18",
        lock: "M 7 11 L 17 11 Q 19 11 19 13 L 19 19 Q 19 21 17 21 L 7 21 Q 5 21 5 19 L 5 13 Q 5 11 7 11 Z M 8 11 L 8 8 A 4 4 0 0 1 16 8 L 16 11"
    })

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.paths[root.kind]
            }
        }
    }
}
