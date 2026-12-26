import Quickshell.Io
import QtQuick

Rectangle {
    id: root

    property bool active: false
    property real cpu: 0
    property real ram: 0
    property real disk: 0
    property real gpu: 0
    property int gpuMhz: 0
    property var last: null

    implicitHeight: rows.implicitHeight + 24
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
            gpuProc.running = true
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

    Process {
        id: gpuProc
        command: ["sh", "-c", 'for c in /sys/class/drm/card*; do [ -r "$c/gt_act_freq_mhz" ] || continue; cat "$c/gt_act_freq_mhz" "$c/gt_min_freq_mhz" "$c/gt_max_freq_mhz"; break; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.trim().split("\n").map(Number)
                if (v.length === 3 && v.every(Number.isFinite) && v[2] > v[1]) {
                    root.gpuMhz = v[0]
                    root.gpu = Math.max(0, Math.min(1, (v[0] - v[1]) / (v[2] - v[1])))
                }
            }
        }
    }

    Grid {
        id: rows
        x: 12
        y: 12
        width: parent.width - 24
        columns: 2
        columnSpacing: 12
        rowSpacing: 12

        Repeater {
            model: [["cpu", "CPU", root.cpu, Math.round(root.cpu * 100) + "%"],
                    ["ram", "RAM", root.ram, Math.round(root.ram * 100) + "%"],
                    ["gpu", "GPU", root.gpu, root.gpuMhz + " MHz"],
                    ["disk", "Disk", root.disk, Math.round(root.disk * 100) + "%"]]

            Item {
                id: tile
                required property var modelData
                width: Math.floor((rows.width - rows.columnSpacing) / 2)
                height: 48

                AbyssIcon {
                    name: tile.modelData[0]
                    size: 48
                    color: Theme.text
                }

                Column {
                    x: 58
                    y: 7
                    width: tile.width - 58
                    spacing: 6

                    Text {
                        text: tile.modelData[1] + "  " + tile.modelData[3]
                        color: Theme.text
                        font.pixelSize: 13
                    }

                    Rectangle {
                        width: parent.width
                        height: 5
                        radius: 3
                        color: Theme.track

                        Rectangle {
                            width: parent.width * Math.max(0, Math.min(1, tile.modelData[2]))
                            height: parent.height
                            radius: 3
                            color: tile.modelData[0] !== "gpu" && tile.modelData[2] > 0.9 ? Theme.danger : Theme.accent
                        }
                    }
                }
            }
        }
    }
}
