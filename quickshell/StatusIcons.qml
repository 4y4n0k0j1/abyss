import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root

    property bool wide: false
    property real iconPx: 20

    signal popupRequested(string name, Item anchor)

    spacing: AbyssSettings.contentGap

    TextMetrics {
        id: percentSample
        text: "100%"
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    IconCapsule {
        Layout.alignment: Qt.AlignHCenter
        padding: AbyssSettings.capsulePadding

        // declared in row order for the wide layout, the second column items drop out of the narrow one
        GridLayout {
            columns: root.wide ? 2 : 1
            rowSpacing: AbyssSettings.iconGap
            columnSpacing: AbyssSettings.iconGap

            SoundIcon {
                id: sound
                Layout.alignment: Qt.AlignCenter
                size: root.iconPx
                onClicked: root.popupRequested("sound", sound)
            }

            StatusIcon {
                visible: root.wide
                Layout.alignment: Qt.AlignCenter
                name: "mic"
                color: AbyssAudio.micMuted ? Theme.danger : Theme.text
                onClicked: AbyssAudio.toggleMic()

                Rectangle {
                    visible: AbyssAudio.micMuted
                    anchors.centerIn: parent
                    width: parent.width * 1.2
                    height: 2
                    rotation: -45
                    color: Theme.danger
                }

                size: root.iconPx
            }

            NetworkIcon {
                id: network
                Layout.alignment: Qt.AlignCenter
                size: root.iconPx
                onClicked: root.popupRequested("network", network)
            }

            StatusIcon {
                visible: root.wide
                Layout.alignment: Qt.AlignCenter
                name: "airplane-mode"
                color: AbyssAirplane.on ? Theme.accent : Theme.text
                onClicked: AbyssAirplane.toggle()
                size: root.iconPx
            }

            StatusIcon {
                Layout.alignment: Qt.AlignCenter
                id: btIcon
                name: "bluetooth"
                color: AbyssBluetooth.tone
                onClicked: root.popupRequested("bluetooth", btIcon)
                size: root.iconPx
            }

            StatusIcon {
                visible: root.wide
                Layout.alignment: Qt.AlignCenter
                id: clip
                name: "clipboard"
                onClicked: root.popupRequested("clipboard", clip)
                size: root.iconPx
            }

            // hidden in the wide layout, only its percentage is shown there
            BatteryIcon {
                id: battery
                visible: !root.wide
                animate: battery.visible || percent.visible
                Layout.alignment: Qt.AlignCenter
                iconPx: root.iconPx
                showPercent: false
                onClicked: root.popupRequested("battery", battery)
            }

            BrightnessIcon {
                id: brightness
                Layout.alignment: Qt.AlignCenter
                size: root.iconPx
                onClicked: root.popupRequested("brightness", brightness)
            }

            Text {
                id: percent

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.popupRequested("battery", percent)
                }
                visible: root.wide
                Layout.alignment: Qt.AlignCenter
                Layout.preferredWidth: percentSample.advanceWidth
                horizontalAlignment: Text.AlignHCenter
                text: Math.round(battery.level * 100) + "%"
                color: battery.tone
                font.pixelSize: 13
                font.weight: Font.DemiBold
                opacity: battery.glow
            }

            DashboardIcon {
                Layout.alignment: Qt.AlignCenter
                Layout.columnSpan: root.wide ? 2 : 1
                size: root.iconPx
            }

            OrbIcon {
                Layout.alignment: Qt.AlignCenter
                Layout.columnSpan: root.wide ? 2 : 1
                size: root.iconPx
            }
        }
    }

    // in the wide layout the power icon lives at the bottom of the bar instead
    PowerIcon {
        visible: !root.wide
        Layout.alignment: Qt.AlignHCenter
        size: root.iconPx
    }
}
