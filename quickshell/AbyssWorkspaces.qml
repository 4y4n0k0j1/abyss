pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // every tag of the first monitor as plain objects: index, active, urgent, count
    property var tags: []

    // how many tags the bar covers, never more than the compositor has
    readonly property int limit: Math.min(tags.length, Math.max(1, AbyssSettings.workspaceCount))

    // overview binds make many tags active at once
    readonly property int activeTotal: tags.filter(t => t.active).length

    // tags with windows, plus the active tag when it is the only one active
    readonly property var shown: tags.filter(t => t.index <= limit && (t.count > 0 || (t.active && activeTotal === 1)))

    property string lastSignature: ""

    function handleLine(line) {
        let data
        try {
            data = JSON.parse(line)
        } catch (e) {
            return
        }

        const mon = (data && Array.isArray(data.all_tags) && data.all_tags.length > 0) ? data.all_tags[0] : null
        if (!mon || !Array.isArray(mon.tags))
            return

        const list = []
        for (let i = 0; i < mon.tags.length; i++) {
            const t = mon.tags[i]
            const idx = parseInt(t.index)
            if (isNaN(idx) || idx < 1)
                continue
            list.push({
                index: idx,
                active: t.is_active === true,
                urgent: t.is_urgent === true,
                count: Math.max(0, parseInt(t.client_count) || 0)
            })
        }

        // identical states arrive often, skipping them avoids rebuilding the bar
        const sig = JSON.stringify(list)
        if (sig === lastSignature)
            return
        lastSignature = sig
        tags = list
    }

    function switchTo(n) {
        const i = Math.floor(n)
        if (!(i >= 1 && i <= tags.length))
            return
        switcher.command = ["mmsg", "dispatch", "view," + i]
        switcher.running = true
    }

    Process {
        id: watcher
        command: ["mmsg", "watch", "all-tags"]
        running: true

        stdout: SplitParser {
            onRead: line => root.handleLine(line)
        }

        // the stream ends when the compositor restarts, so start it again
        onExited: restartTimer.start()
    }

    Timer {
        id: restartTimer
        interval: 2000
        onTriggered: watcher.running = true
    }

    Process {
        id: switcher
    }
}
