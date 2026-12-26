pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool watching: false
    property bool loaded: false
    property real downRate: 0
    property real upRate: 0
    property var days: ({})
    property var last: null
    property real lastTime: 0
    property real savedTime: 0
    property string todayKey: Qt.formatDate(new Date(), "yyyy-MM-dd")

    readonly property real today: days[todayKey] || 0
    readonly property real month: {
        const prefix = todayKey.slice(0, 7)
        return Object.keys(days).filter(k => k.startsWith(prefix)).reduce((sum, k) => sum + days[k], 0)
    }
    readonly property var week: {
        const p = todayKey.split("-").map(Number)
        const list = []
        for (let i = 6; i >= 0; i--) {
            const d = new Date(p[0], p[1] - 1, p[2] - i)
            list.push({ label: Qt.formatDate(d, "ddd"), bytes: days[Qt.formatDate(d, "yyyy-MM-dd")] || 0 })
        }
        return list
    }

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/abyss"

    function count(value) {
        const n = Number(value)
        return Number.isFinite(n) && n >= 0 ? n : 0
    }

    function load(raw) {
        try {
            const data = JSON.parse(raw)
            const clean = {}
            for (const k in data.days)
                if (/^\d{4}-\d{2}-\d{2}$/.test(k))
                    clean[k] = count(data.days[k])
            days = clean
            if (typeof data.boot === "string" && data.ifaces)
                last = { boot: data.boot, ifaces: data.ifaces }
        } catch (e) {
            console.warn("abyss data: state file unreadable, starting fresh")
        }
        loaded = true
    }

    function update(output) {
        const lines = output.trim().split("\n")
        const boot = lines.shift()
        if (!boot)
            return

        const now = Date.now()
        const ifaces = {}
        let down = 0
        let up = 0

        for (const line of lines) {
            const f = line.split(" ")
            const rx = count(f[1])
            const tx = count(f[2])
            ifaces[f[0]] = [rx, tx]
            if (!last)
                continue
            const old = last.boot === boot ? last.ifaces[f[0]] : null
            down += old && rx >= old[0] ? rx - old[0] : rx
            up += old && tx >= old[1] ? tx - old[1] : tx
        }

        const seconds = (now - lastTime) / 1000
        const live = lastTime > 0 && seconds > 0 && seconds < 5
        downRate = live ? down / seconds : 0
        upRate = live ? up / seconds : 0

        todayKey = Qt.formatDate(new Date(), "yyyy-MM-dd")
        const next = Object.assign({}, days)
        next[todayKey] = (next[todayKey] || 0) + down + up
        for (const k of Object.keys(next).sort().slice(0, -62))
            delete next[k]
        days = next

        last = { boot: boot, ifaces: ifaces }
        lastTime = now

        if (now - savedTime >= 30000) {
            store.setText(JSON.stringify({ boot: boot, ifaces: ifaces, days: next }))
            savedTime = now
        }
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", "-m", "700", stateDir])

    onWatchingChanged: if (loaded) reader.running = true

    FileView {
        id: store
        path: root.stateDir + "/data-usage.json"
        onLoaded: root.load(text())
        onLoadFailed: root.loaded = true
    }

    Process {
        id: reader
        command: ["sh", "-c", 'cat /proc/sys/kernel/random/boot_id; for d in /sys/class/net/*; do [ -e "$d/device" ] || continue; echo "${d##*/} $(cat "$d/statistics/rx_bytes") $(cat "$d/statistics/tx_bytes")"; done']
        stdout: StdioCollector {
            onStreamFinished: root.update(text)
        }
    }

    Timer {
        interval: root.watching ? 2000 : 60000
        running: root.loaded
        repeat: true
        triggeredOnStart: true
        onTriggered: reader.running = true
    }
}
