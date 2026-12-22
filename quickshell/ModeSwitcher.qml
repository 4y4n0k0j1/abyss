import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    readonly property var modes: [
        { label: "Power saver", icon: "power-saver", tone: Theme.wifiConnected, value: PowerProfile.PowerSaver },
        { label: "Balanced", icon: "power-balanced", tone: Theme.bluetoothConnected, value: PowerProfile.Balanced },
        { label: "Performance", icon: "power-performance", tone: Theme.danger, value: PowerProfile.Performance }
    ]
    readonly property int current: Math.max(0, modes.findIndex(m => m.value === PowerProfiles.profile))
    readonly property color tone: modes[current].tone
    readonly property real slot: (width - 6) / modes.length

    Layout.fillWidth: true
    implicitHeight: 38
    radius: height / 2
    color: Theme.capsule

    Rectangle {
        x: 3 + root.current * root.slot
        y: 3
        width: root.slot
        height: root.height - 6
        radius: height / 2
        color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.22)
        border.width: 1
        border.color: root.tone

        Behavior on x {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
    }

    Repeater {
        model: root.modes

        Item {
            id: segment

            required property var modelData
            required property int index
            readonly property bool available: modelData.value !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile

            x: 3 + index * root.slot
            width: root.slot
            height: root.height
            opacity: available ? 1 : 0.35

            StatusIcon {
                anchors.centerIn: parent
                name: segment.modelData.icon
                size: 18
                color: root.current === segment.index ? segment.modelData.tone : Theme.muted
            }

            MouseArea {
                anchors.fill: parent
                enabled: segment.available
                cursorShape: Qt.PointingHandCursor
                onClicked: PowerProfiles.profile = segment.modelData.value
            }
        }
    }
}
