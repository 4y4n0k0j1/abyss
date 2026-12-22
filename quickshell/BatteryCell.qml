import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var dev
    property string title
    property bool expanded: false
    signal toggled()

    readonly property string node: dev && /^BAT[0-9]+$/.test(dev.nativePath) ? dev.nativePath : ""
    readonly property string base: expanded && node ? "/sys/class/power_supply/" + node + "/" : ""
    readonly property int health: dev && dev.healthSupported && dev.healthPercentage > 0 ? Math.round(dev.healthPercentage) : -1

    property int cycles: -1
    property int limit: -1

    function parse(raw, min, max) {
        const n = parseInt(raw.trim(), 10)
        return n >= min && n <= max ? n : -1
    }

    FileView {
        path: root.base ? root.base + "cycle_count" : ""
        onLoaded: root.cycles = root.parse(text(), 1, 100000)
    }

    FileView {
        path: root.base ? root.base + "charge_control_end_threshold" : ""
        onLoaded: root.limit = root.parse(text(), 1, 100)
    }

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + 16
    radius: 10
    color: Theme.capsule
    clip: true

    Behavior on implicitHeight {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 8
        spacing: 6

        Item {
            Layout.fillWidth: true
            implicitHeight: header.implicitHeight

            RowLayout {
                id: header
                anchors.fill: parent

                Text {
                    Layout.fillWidth: true
                    text: (root.expanded ? "▾ " : "▸ ") + root.title
                    color: Theme.text
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                Text {
                    text: root.dev ? Math.round(root.dev.percentage * 100) + "%" : ""
                    color: Theme.text
                    font.pixelSize: 12
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggled()
            }
        }

        ColumnLayout {
            visible: root.expanded
            Layout.fillWidth: true
            spacing: 6

            StatRow {
                label: "State"
                value: root.dev ? AbyssBattery.describe(root.dev) : ""
            }
            StatRow {
                label: "Health"
                value: root.health < 0 ? "Not reported" : root.health + "%"
                tone: root.health >= 0 && root.health < 60 ? Theme.danger : Theme.text
            }
            StatRow {
                label: "Wear"
                value: root.health < 0 ? "Not reported" : Math.max(0, 100 - root.health) + "%"
            }
            StatRow {
                label: "Holds now"
                value: root.dev ? root.dev.energyCapacity.toFixed(1) + " Wh" : ""
            }
            StatRow {
                label: "When new"
                value: root.dev && root.health > 0 ? (root.dev.energyCapacity * 100 / root.dev.healthPercentage).toFixed(1) + " Wh" : "Not reported"
            }
            StatRow {
                label: "Cycles"
                value: root.cycles < 0 ? "Not reported" : String(root.cycles)
            }
            StatRow {
                label: "Charge limit"
                value: root.limit < 0 ? "Not supported" : root.limit + "%"
            }
        }
    }
}
