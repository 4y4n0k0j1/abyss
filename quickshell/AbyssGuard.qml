pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property string script: Quickshell.env("HOME") + "/abyss/scripts/abyss-paste-guard"
    readonly property var labels: ({
        run: "Contains commands that run as soon as you paste",
        pipe: "Downloads something and runs it straight away",
        control: "Contains hidden characters",
        secret: "Looks like a password or key"
    })
    property var reasons: []
    property bool toastOpen: false
    readonly property bool risky: reasons.length > 0

    function verdict(line) {
        reasons = line.split(",").filter(r => labels[r] !== undefined)
        toastOpen = risky
    }

    function dismiss() {
        reasons = []
        toastOpen = false
    }

    function clear() {
        Quickshell.execDetached([script, "clear"])
        dismiss()
    }

    Process {
        running: AbyssSettings.pasteGuard
        command: ["wl-paste", "--type", "text", "--watch", root.script, "check"]
        stdout: SplitParser {
            onRead: data => root.verdict(data)
        }
        onRunningChanged: if (!running) root.dismiss()
    }
}
