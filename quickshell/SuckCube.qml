import QtQuick

Item {
    id: root

    property string text: ""
    property real homeX: 0
    property real portX: 0
    property real portY: 0
    property real fromX: 0
    property real fromY: 0
    property real size: 40

    property real out: 0
    property real eat: 0
    property real gulp: 0

    signal landed()
    signal gone()

    Rectangle {
        width: root.size
        height: width
        x: root.homeX + (root.portX - root.homeX) * root.out - width / 2
        y: root.portY - height / 2
        radius: 5
        color: "black"
        border.width: 1.5
        border.color: AbyssSettings.cubePathColor
        opacity: Math.min(1, root.out * 3)
        scale: 0.3 + 0.7 * root.out + 0.2 * root.gulp
    }

    Text {
        x: root.fromX + (root.portX - root.fromX) * root.eat - width / 2
        y: root.fromY + (root.portY - root.fromY) * root.eat - height / 2
        text: root.text
        textFormat: Text.PlainText
        color: "black"
        style: AbyssSettings.cubeLetterOutline === "" ? Text.Normal : Text.Outline
        styleColor: AbyssSettings.cubeLetterOutline || "transparent"
        font.pixelSize: 44
        font.weight: Font.Bold
        opacity: root.eat > 0 && root.eat < 1 ? Math.min(1, root.eat * 6) : 0
        scale: 1 - 0.8 * Math.max(0, (root.eat - 0.7) / 0.3)
    }

    SequentialAnimation {
        running: true
        NumberAnimation { target: root; property: "out"; to: 1; duration: 180; easing.type: Easing.OutBack }
        NumberAnimation { target: root; property: "eat"; to: 1; duration: 420; easing.type: Easing.InQuad }
        NumberAnimation { target: root; property: "gulp"; to: 1; duration: 70 }
        NumberAnimation { target: root; property: "gulp"; to: 0; duration: 90 }
        NumberAnimation { target: root; property: "out"; to: 0; duration: 220; easing.type: Easing.InCubic }
        ScriptAction {
            script: {
                root.landed()
                root.gone()
                root.destroy()
            }
        }
    }
}
