import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    visible: AbyssPorts.toastOpen && !AbyssDashboard.open
    anchors.top: true
    anchors.right: true
    margins.top: AbyssGuard.toastOpen ? 220 : 16
    margins.right: 16
    implicitWidth: 360
    implicitHeight: body.implicitHeight + 28
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "abyss-ports"

    component Action: Text {
        id: action
        signal pressed()
        font.pixelSize: 13

        MouseArea {
            anchors.fill: parent
            anchors.margins: -7
            cursorShape: Qt.PointingHandCursor
            onClicked: action.pressed()
        }
    }

    Rectangle {
        property real pulse: 1
        anchors.fill: parent
        radius: 18
        color: Qt.rgba(0, 0, 0, 0.93)
        border.width: 2
        border.color: Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, pulse)

        SequentialAnimation on pulse {
            running: AbyssPorts.toastOpen
            loops: Animation.Infinite
            NumberAnimation { from: 1; to: 0.25; duration: 600; easing.type: Easing.InOutSine }
            NumberAnimation { from: 0.25; to: 1; duration: 600; easing.type: Easing.InOutSine }
        }

        HoverHandler { id: hover }

        Timer {
            interval: Math.max(5, AbyssSettings.portToastSeconds) * 1000
            running: AbyssPorts.toastOpen && !hover.hovered
            onTriggered: AbyssPorts.toastOpen = false
        }

        Column {
            id: body
            x: 14
            y: 14
            width: parent.width - 28
            spacing: 8

            Text {
                text: "New port open to the network"
                color: Theme.danger
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            Repeater {
                model: AbyssPorts.alerts.slice(0, 3)

                Item {
                    id: row
                    required property var modelData
                    width: body.width
                    height: 18

                    Text {
                        anchors.left: parent.left
                        anchors.right: trust.left
                        anchors.rightMargin: 8
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: row.modelData.name + "  " + row.modelData.proto + " " + row.modelData.port
                        color: Theme.text
                        font.pixelSize: 13
                    }

                    Action {
                        id: trust
                        anchors.right: parent.right
                        text: "Trust"
                        color: Theme.accent
                        onPressed: AbyssPorts.setTrust(row.modelData.key, true)
                    }
                }
            }

            Text {
                visible: AbyssPorts.alerts.length > 3
                text: "and " + (AbyssPorts.alerts.length - 3) + " more"
                color: Theme.muted
                font.pixelSize: 12
            }

            Row {
                spacing: 20

                Action {
                    text: "Review in sidebar"
                    color: Theme.text
                    onPressed: {
                        AbyssPorts.toastOpen = false
                        AbyssDashboard.open = true
                    }
                }

                Action {
                    text: "Dismiss"
                    color: Theme.muted
                    onPressed: AbyssPorts.toastOpen = false
                }
            }
        }
    }
}
