pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string script: home + "/.local/bin/abyss-clip"
    readonly property string pinDir: (Quickshell.env("XDG_STATE_HOME") || home + "/.local/state") + "/abyss/clips/pins"
    readonly property string thumbDir: Quickshell.env("XDG_RUNTIME_DIR") + "/abyss-thumbs"
    property var history: []
    property var pins: []
    readonly property var items: pins.concat(history)

    function parse(out, pinned) {
        return out.split("\n").filter(l => l.indexOf("\t") > 0).map(l => {
            const id = l.slice(0, l.indexOf("\t"))
            const text = l.slice(l.indexOf("\t") + 1)
            const image = text === "[[image]]" || text.startsWith("[[ binary data")
            return { id, text, image, pinned }
        })
    }

    function refresh() {
        historyList.running = true
        pinList.running = true
    }

    function run(verb, id) {
        if (runner.running)
            return
        runner.command = id === undefined ? [script, verb] : [script, verb, id]
        runner.running = true
    }

    function copy(item) {
        Quickshell.execDetached([script, item.pinned ? "pin-copy" : "copy", item.id])
    }

    Process {
        running: true
        command: ["wl-paste", "--type", "text", "--watch", root.script, "store"]
    }

    Process {
        running: true
        command: ["wl-paste", "--type", "image", "--watch", root.script, "store"]
    }

    Process {
        id: runner
        onExited: root.refresh()
    }

    Process {
        id: historyList
        command: [root.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: root.history = root.parse(text, false)
        }
    }

    Process {
        id: pinList
        command: [root.script, "pins"]
        stdout: StdioCollector {
            onStreamFinished: root.pins = root.parse(text, true).reverse()
        }
    }
}
