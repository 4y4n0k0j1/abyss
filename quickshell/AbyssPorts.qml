pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property string script: Quickshell.env("HOME") + "/abyss/scripts/abyss-ports"
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/abyss"
    property bool watching: false
    property bool loaded: false
    property string raw: ""
    property var entries: []
    property var trusted: ({})
    property var alerts: []
    property var announced: ({})
    property bool toastOpen: false

    onEntriesChanged: notice()
    onTrustedChanged: notice()
    onLoadedChanged: notice()
    onWatchingChanged: if (watching && AbyssSettings.portWatcher) scanner.running = true
    readonly property var fresh: entries.filter(e => !trusted[e.key])
    readonly property var known: entries.filter(e => trusted[e.key])

    function notice() {
        if (!loaded)
            return
        const seen = {}
        const list = []
        let added = false
        for (const e of entries) {
            if (!e.exposed || trusted[e.key])
                continue
            const id = e.proto + e.port + e.key
            seen[id] = true
            list.push(e)
            if (!announced[id])
                added = true
        }
        announced = seen
        alerts = list
        if (list.length === 0 || !AbyssSettings.portToast)
            toastOpen = false
        else if (added)
            toastOpen = true
    }

    function load(text) {
        const next = {}
        try {
            for (const key of JSON.parse(text))
                next[key] = true
        } catch (e) {
            console.warn("abyss ports: trust file unreadable")
        }
        trusted = next
        loaded = true
    }

    function setTrust(key, on) {
        if (!loaded)
            return
        const next = Object.assign({}, trusted)
        if (on)
            next[key] = true
        else
            delete next[key]
        trusted = next
        store.setText(JSON.stringify(Object.keys(next)))
    }

    function stop(entry) {
        Quickshell.execDetached([script, "stop", String(entry.pid), entry.start])
        again.restart()
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", "-m", "700", stateDir])

    FileView {
        id: store
        path: root.stateDir + "/trusted-ports.json"
        onLoaded: root.load(text())
        onLoadFailed: root.loaded = true
    }

    Process {
        id: scanner
        command: [root.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text === root.raw)
                    return
                try {
                    root.entries = JSON.parse(text)
                    root.raw = text
                } catch (e) {
                    console.warn("abyss ports: scan failed")
                }
            }
        }
    }

    Timer {
        interval: root.watching ? Math.max(2, AbyssSettings.portRefreshSeconds) * 1000 : Math.max(5, AbyssSettings.portToastScanSeconds) * 1000
        running: AbyssSettings.portWatcher && (root.watching || AbyssSettings.portToast)
        repeat: true
        triggeredOnStart: true
        onTriggered: scanner.running = true
    }

    Timer {
        id: again
        interval: 700
        onTriggered: scanner.running = true
    }
}
