pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool on: false

    function toggle() {
        setter.command = ["/usr/sbin/rfkill", on ? "unblock" : "block", "all"]
        setter.running = true
    }

    Process {
        id: setter
        onExited: reader.running = true
    }

    Process {
        id: reader
        command: ["/usr/sbin/rfkill", "-n", "-o", "SOFT"]
        stdout: StdioCollector {
            onStreamFinished: {
                const states = text.trim().split("\n")
                root.on = states.every(s => s.trim() === "blocked")
            }
        }
    }

    Process {
        running: true
        command: ["stdbuf", "-oL", "/usr/sbin/rfkill", "event"]
        stdout: SplitParser {
            onRead: reader.running = true
        }
    }
}
