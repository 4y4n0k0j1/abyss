import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        readonly property string corner: AbyssSettings.quoteCorner
        readonly property bool atTop: corner.startsWith("top")
        readonly property bool atLeft: corner.endsWith("left")

        screen: modelData
        visible: AbyssSettings.quoteShow && AbyssSettings.quoteText.trim() !== ""
        anchors.top: atTop
        anchors.bottom: !atTop
        anchors.left: atLeft
        anchors.right: !atLeft
        implicitWidth: Math.ceil(label.width) + 48
        implicitHeight: Math.ceil(label.height) + 48
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "abyss-quote"
        mask: Region {}

        Text {
            id: label
            anchors.centerIn: parent
            width: Math.min(implicitWidth, win.screen.width * 0.6)
            wrapMode: Text.WordWrap
            horizontalAlignment: win.atLeft ? Text.AlignLeft : Text.AlignRight
            text: AbyssSettings.quoteText
            textFormat: Text.PlainText
            color: /^#[0-9a-fA-F]{6}$/.test(AbyssSettings.quoteColor) ? AbyssSettings.quoteColor : "#ffffff"
            font.family: AbyssSettings.quoteFont || Qt.application.font.family
            font.pixelSize: Math.max(12, Math.min(120, AbyssSettings.quoteSize || 32))
            layer.enabled: AbyssSettings.quoteShadow
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowBlur: 0.6
                shadowVerticalOffset: 2
            }
        }
    }
}
