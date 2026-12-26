import QtQuick

Rectangle {
    id: root

    property bool active: false
    readonly property real peak: Math.max(1, ...AbyssData.week.map(d => d.bytes))

    function size(bytes) {
        if (bytes >= 1073741824)
            return (bytes / 1073741824).toFixed(2) + " GB"
        if (bytes >= 1048576)
            return (bytes / 1048576).toFixed(1) + " MB"
        return Math.round(bytes / 1024) + " KB"
    }

    implicitHeight: column.implicitHeight + 24
    radius: 18
    color: Theme.capsule

    Binding {
        target: AbyssData
        property: "watching"
        value: root.active
    }

    Column {
        id: column
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 8

        Text {
            text: "↓ " + root.size(AbyssData.downRate) + "/s    ↑ " + root.size(AbyssData.upRate) + "/s"
            color: Theme.text
            font.pixelSize: 13
        }

        Repeater {
            model: [["Today", AbyssData.today, AbyssSettings.dataDailyLimitMB],
                    ["Month", AbyssData.month, AbyssSettings.dataMonthlyLimitMB]]

            Column {
                id: line
                required property var modelData
                readonly property real limit: Math.max(0, modelData[2]) * 1048576
                readonly property real part: limit > 0 ? modelData[1] / limit : 0
                width: column.width
                spacing: 4

                Text {
                    text: line.modelData[0] + "  " + root.size(line.modelData[1]) + (line.limit > 0 ? " of " + root.size(line.limit) : "")
                    color: line.part >= 1 ? Theme.danger : line.part >= 0.8 ? Theme.warning : Theme.muted
                    font.pixelSize: 12
                }

                Rectangle {
                    visible: line.limit > 0
                    width: parent.width
                    height: 5
                    radius: 3
                    color: Theme.track

                    Rectangle {
                        width: parent.width * Math.min(1, line.part)
                        height: parent.height
                        radius: 3
                        color: line.part >= 1 ? Theme.danger : line.part >= 0.8 ? Theme.warning : Theme.accent
                    }
                }
            }
        }

        Row {
            width: parent.width

            Repeater {
                model: AbyssData.week

                Column {
                    id: day
                    required property var modelData
                    width: column.width / 7
                    spacing: 3

                    Item {
                        width: parent.width
                        height: 34

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 14
                            height: Math.max(2, parent.height * day.modelData.bytes / root.peak)
                            radius: 3
                            color: Theme.accent
                        }
                    }

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: day.modelData.label
                        color: Theme.muted
                        font.pixelSize: 10
                    }
                }
            }
        }
    }
}
