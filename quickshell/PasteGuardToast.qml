import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    visible: AbyssGuard.toastOpen
    anchors.top: true
    anchors.right: true
    margins.top: 16
    margins.right: 16
    implicitWidth: 360
    implicitHeight: body.implicitHeight + 28
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "abyss-guard"

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: Qt.rgba(0, 0, 0, 0.93)
        id: card
        property real pulse: 1
        border.width: 2
        border.color: Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, pulse)

        SequentialAnimation on pulse {
            running: AbyssGuard.toastOpen
            loops: Animation.Infinite
            NumberAnimation { from: 1; to: 0.25; duration: 600; easing.type: Easing.InOutSine }
            NumberAnimation { from: 0.25; to: 1; duration: 600; easing.type: Easing.InOutSine }
        }

        HoverHandler { id: hover }

        Timer {
            interval: Math.max(5, AbyssSettings.pasteGuardToastSeconds) * 1000
            running: AbyssGuard.toastOpen && !hover.hovered
            onTriggered: AbyssGuard.toastOpen = false
        }

        Column {
            id: body
            x: 14
            y: 14
            width: parent.width - 28
            spacing: 8

            Text {
                text: "Check before you paste"
                color: Theme.warning
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            Repeater {
                model: AbyssGuard.reasons

                Text {
                    required property string modelData
                    width: body.width
                    wrapMode: Text.WordWrap
                    text: AbyssGuard.labels[modelData]
                    color: Theme.text
                    font.pixelSize: 13
                }
            }

            Row {
                spacing: 20

                Text {
                    text: "Clear clipboard"
                    color: Theme.danger
                    font.pixelSize: 13
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        cursorShape: Qt.PointingHandCursor
                        onClicked: AbyssGuard.clear()
                    }
                }

                Text {
                    text: "Dismiss"
                    color: Theme.muted
                    font.pixelSize: 13
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        cursorShape: Qt.PointingHandCursor
                        onClicked: AbyssGuard.dismiss()
                    }
                }
            }
        }
    }
}
