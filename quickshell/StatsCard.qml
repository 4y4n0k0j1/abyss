import Quickshell.Io
import QtQuick

Rectangle {
    id: root

    property bool active: false
    property real cpu: 0
    property real ram: 0
    property real disk: 0
    property var last: null

    implicitHeight: 80
    radius: 18
    color: Theme.capsule

    Timer {
        interval: 2000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            proc.running = true
            df.running = true
        }
    }

    Process {
        id: proc
        command: ["cat", "/proc/stat", "/proc/meminfo"]
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
                const now = { total: v.reduce((a, b) => a + b, 0), idle: v[3] + v[4] }
                if (root.last && now.total > root.last.total)
                    root.cpu = 1 - (now.idle - root.last.idle) / (now.total - root.last.total)
                root.last = now
                const total = /MemTotal:\s+(\d+)/.exec(text)
                const free = /MemAvailable:\s+(\d+)/.exec(text)
                if (total && free)
                    root.ram = 1 - Number(free[1]) / Number(total[1])
            }
        }
    }

    Process {
        id: df
        command: ["df", "-P", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = /(\d+)%/.exec(text)
                if (m)
                    root.disk = Number(m[1]) / 100
            }
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 7

        Repeater {
            model: [["CPU", root.cpu], ["RAM", root.ram], ["Disk", root.disk]]

            Item {
                id: line
                required property var modelData
                width: parent.width
                height: 14

                Text {
                    text: line.modelData[0]
                    color: Theme.muted
                    font.pixelSize: 12
                }

                Rectangle {
                    x: 44
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 90
                    height: 5
                    radius: 3
                    color: Theme.track

                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, line.modelData[1]))
                        height: parent.height
                        radius: 3
                        color: line.modelData[1] > 0.9 ? Theme.danger : Theme.accent
                    }
                }

                Text {
                    anchors.right: parent.right
                    text: Math.round(line.modelData[1] * 100) + "%"
                    color: Theme.text
                    font.pixelSize: 12
                }
            }
        }
    }
}
