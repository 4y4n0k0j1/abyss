pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool open: false
    property string note: ""
    readonly property string dir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/abyss"

    function clean(t) {
        return String(t || "").replace(/[\u0000-\u001F\u007F]/g, " ").trim().slice(0, 120)
    }

    function save(t) {
        note = clean(t)
        file.setText(note)
    }

    FileView {
        id: file
        path: root.dir + "/note.txt"
        printErrors: false
        onLoaded: root.note = root.clean(text())
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", "-m", "700", dir])
}
