pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // matrix is 6 by 6
    readonly property int slots: 36

    // launches per app id, an object with no prototype so odd ids can never hit built-in names
    property var counts: Object.create(null)

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/abyss"

    // every launchable app without hidden ones or duplicates, alphabetical
    readonly property var all: {
        const seen = Object.create(null)
        const out = []
        const list = DesktopEntries.applications.values
        for (let i = 0; i < list.length; i++) {
            const e = list[i]
            if (e.noDisplay || e.id === "" || seen[e.id])
                continue
            seen[e.id] = true
            out.push(e)
        }
        out.sort((a, b) => a.name.localeCompare(b.name))
        return out
    }

    // most launched first, apps never launched fill the rest alphabetically
    readonly property var top: {
        const c = counts
        const ranked = all.slice()
        ranked.sort((a, b) => ((c[b.id] || 0) - (c[a.id] || 0)) || a.name.localeCompare(b.name))
        return ranked.slice(0, slots)
    }

    function launch(entry) {
        if (!entry)
            return

        // a fresh object each time, so everything bound to counts updates
        const next = Object.create(null)
        for (const k in counts)
            next[k] = counts[k]
        next[entry.id] = Math.min((next[entry.id] || 0) + 1, 1000000)
        counts = next
        saveTimer.restart()
        entry.execute()
    }

    function launchById(appId) {
        for (let i = 0; i < all.length; i++) {
            if (all[i].id === appId) {
                launch(all[i])
                return "launched " + all[i].name
            }
        }
        return "no app with id " + appId
    }

    // the file is only a hint, so anything odd in it is dropped instead of trusted
    function parse(text) {
        const out = Object.create(null)
        try {
            const data = JSON.parse(text)
            if (data === null || typeof data !== "object" || Array.isArray(data))
                return out
            for (const k of Object.keys(data)) {
                const v = data[k]
                if (typeof v === "number" && isFinite(v) && v > 0)
                    out[k] = Math.min(Math.floor(v), 1000000)
            }
        } catch (e) {
            // a damaged file means starting from zero
        }
        return out
    }

    // best matches first, name prefix beats word prefix beats substring beats keyword
    // the text is only ever compared with names, it is never run or passed to a command
    function search(query) {
        const q = query.trim().toLowerCase()
        if (q === "")
            return []
        const c = counts
        const scored = []
        for (let i = 0; i < all.length; i++) {
            const e = all[i]
            const name = e.name.toLowerCase()
            let s = 0
            if (name.startsWith(q))
                s = 100
            else if (name.indexOf(" " + q) !== -1)
                s = 80
            else if (name.indexOf(q) !== -1)
                s = 60
            else {
                const words = e.keywords
                for (let j = 0; j < words.length; j++) {
                    if (words[j].toLowerCase().indexOf(q) !== -1) {
                        s = 30
                        break
                    }
                }
            }
            if (s > 0)
                scored.push({ entry: e, score: s + Math.min(c[e.id] || 0, 20) / 2 })
        }
        scored.sort((a, b) => (b.score - a.score) || a.entry.name.localeCompare(b.entry.name))
        return scored.map(x => x.entry)
    }

    function debugTop(n) {
        return "apps " + all.length + "\n" + top.slice(0, n).map(e => e.name + " (" + (counts[e.id] || 0) + ")").join("\n")
    }

    // a directory only you can enter, so the launch history is not readable by other users
    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", "-m", "700", stateDir])

    FileView {
        id: file
        path: root.stateDir + "/launch-counts.json"
        onLoaded: root.counts = root.parse(text())
    }

    // saving a second after the last launch, so a burst of launches is one write
    Timer {
        id: saveTimer
        interval: 1000
        onTriggered: file.setText(JSON.stringify(root.counts))
    }
}
