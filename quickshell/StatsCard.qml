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
    property var mem: ({ total: 0, avail: 0, free: 0, cache: 0, swapTotal: 0, swapFree: 0 })
    // -1 means the sensor does not exist
    property int fanRpm: -1
    property real boardTemp: -1

    function gib(kb) {
        return (kb / 1048576).toFixed(1)
    }

    implicitHeight: body.implicitHeight + 24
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
            sensors.running = true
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
                const kb = key => {
                    const m = new RegExp("^" + key + ":\\s+(\\d+)", "m").exec(text)
                    return m ? Number(m[1]) : 0
                }
                root.mem = {
                    total: kb("MemTotal"), avail: kb("MemAvailable"), free: kb("MemFree"),
                    cache: kb("Buffers") + kb("Cached") + kb("SReclaimable"),
                    swapTotal: kb("SwapTotal"), swapFree: kb("SwapFree")
                }
                if (root.mem.total > 0)
                    root.ram = 1 - root.mem.avail / root.mem.total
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

    Process {
        id: sensors
        command: ["sh", "-c", 'for d in /sys/class/hwmon/hwmon*; do n=$(cat "$d/name"); [ -r "$d/fan1_input" ] && echo "fan $(cat "$d/fan1_input")"; case "$n" in pch_*) echo "pch $(cat "$d/temp1_input")";; acpitz) echo "acpi $(cat "$d/temp1_input")";; esac; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const fan = /^fan (\d+)/m.exec(text)
                const board = /^pch (\d+)/m.exec(text) || /^acpi (\d+)/m.exec(text)
                root.fanRpm = fan ? Number(fan[1]) : -1
                root.boardTemp = board ? Number(board[1]) / 1000 : -1
            }
        }
    }

    Column {
        id: body
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 10

        Grid {
            id: rows
            width: parent.width
            columns: 2
            columnSpacing: 12
            rowSpacing: 10

            Repeater {
                // icon, label, bar fill, value, red above this (2 means never)
                model: [["cpu", "CPU", root.cpu, Math.round(root.cpu * 100) + "%", 0.9],
                        ["gpu", "GPU", root.gpu, root.gpuMhz + " MHz", 2],
                        ["ram", "RAM", root.ram, Math.round(root.ram * 100) + "%", 0.9],
                        ["disk", "Disk", root.disk, Math.round(root.disk * 100) + "%", 0.9],
                        ["fan", "Fan", root.fanRpm / 5000, root.fanRpm < 0 ? "n/a" : root.fanRpm + " RPM", 2],
                        ["mobo-temp", "Board", root.boardTemp / 100, root.boardTemp < 0 ? "n/a" : Math.round(root.boardTemp) + "°C", 0.8]]

                Item {
                    id: tile
                    required property var modelData
                    width: Math.floor((rows.width - rows.columnSpacing) / 2)
                    height: 40

                    AbyssIcon {
                        name: tile.modelData[0]
                        size: 40
                        color: Theme.text
                    }

                    Column {
                        x: 50
                        y: 5
                        width: tile.width - 50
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
                                color: tile.modelData[2] > tile.modelData[4] ? Theme.danger : Theme.accent
                            }
                        }
                    }
                }
            }
        }

        Text {
            width: parent.width
            wrapMode: Text.WordWrap
            color: Theme.muted
            font.pixelSize: 12
            text: "RAM in use " + root.gib(root.mem.total - root.mem.avail) + " of " + root.gib(root.mem.total)
                + " GiB, available " + root.gib(root.mem.avail) + "\nCache " + root.gib(root.mem.cache)
                + ", free " + root.gib(root.mem.free) + ", swap " + root.gib(root.mem.swapTotal - root.mem.swapFree)
                + " of " + root.gib(root.mem.swapTotal)
        }
    }
}
