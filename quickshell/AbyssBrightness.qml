pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property real step: Math.max(0.01, Math.min(0.5, AbyssSettings.brightnessStep / 100))
    readonly property real minLevel: Math.max(0.01, AbyssSettings.brightnessMin / 100)

    property bool available: false
    property bool writeFailed: false
    property real level: 0.5

    // a value waiting to be sent, negative means nothing is waiting
    property real wanted: -1

    // brightnessctl -m prints: device,class,current,percent,max
    function parse(text) {
        const parts = text.trim().split(",")
        if (parts.length < 5) {
            available = false
            return
        }

        const cur = parseInt(parts[2])
        const max = parseInt(parts[4])
        if (isNaN(cur) || !(max > 0)) {
            available = false
            return
        }

        available = true

        // never overwrite what the user is dragging with an older reading
        if (wanted < 0 && !writer.running)
            level = Math.max(0, Math.min(1, cur / max))
    }

    function refresh() {
        if (!reader.running)
            reader.running = true
    }

    function setLevel(v) {
        if (!available || isNaN(v))
            return
        level = Math.max(minLevel, Math.min(1, v))
        wanted = level
        if (!sendTimer.running)
            sendTimer.start()
    }

    function nudge(delta) {
        setLevel(level + delta)
    }

    Component.onCompleted: refresh()

    Process {
        id: reader
        command: ["brightnessctl", "-m"]

        stdout: StdioCollector {
            onStreamFinished: root.parse(this.text)
        }
    }

    Process {
        id: writer

        onExited: (exitCode, exitStatus) => {
            root.writeFailed = exitCode !== 0
            if (root.wanted < 0)
                root.refresh()
        }
    }

    // sends at most one write per interval, always the latest value
    Timer {
        id: sendTimer
        interval: 40

        onTriggered: {
            if (root.wanted < 0)
                return

            if (writer.running) {
                sendTimer.start()
                return
            }

            const pct = Math.round(root.wanted * 100)
            root.wanted = -1
            writer.command = ["brightnessctl", "set", pct + "%"]
            writer.running = true
        }
    }
}
