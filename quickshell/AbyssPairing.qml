pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var device: null
    property string status: ""
    property string prompt: ""
    property string code: ""
    property string message: ""
    property string buffer: ""
    property var queue: []
    readonly property bool busy: status === "pairing"

    function start(d) {
        // only a well formed address may reach stdin
        if (proc.running || !d || !/^([0-9A-F]{2}:){5}[0-9A-F]{2}$/i.test(d.address))
            return
        device = d
        status = "pairing"
        prompt = code = message = buffer = ""
        queue = ["agent off", "agent KeyboardDisplay", "default-agent", "pair " + d.address]
        proc.running = true
    }

    function cancel() {
        proc.running = false
        status = prompt = code = message = ""
        device = null
    }

    function answer(value) {
        const v = String(value)
        const ok = prompt === "confirm" ? /^(yes|no)$/.test(v)
            : prompt === "passkey" ? /^\d{1,6}$/.test(v)
            : prompt === "pin" ? /^[0-9A-Za-z]{1,16}$/.test(v) : false
        if (!ok)
            return
        proc.write(v + "\n")
        prompt = ""
    }

    function fail(reason) {
        status = "failed"
        message = reason
        prompt = ""
        proc.running = false
    }

    function read(chunk) {
        // strip the colour codes and readline markers
        buffer = (buffer + chunk.replace(/\x1b\[[0-9;]*[A-Za-z]|[\x01\x02]/g, "")).slice(-600)
        let m
        if (buffer.includes("Pairing successful")) {
            buffer = ""
            status = "done"
            prompt = ""
            proc.write("trust " + device.address + "\n")
            finish.start()
        } else if ((m = buffer.match(/Failed to pair: (\S+)/))) {
            fail(m[1].replace("org.bluez.Error.", ""))
        } else if ((m = buffer.match(/Confirm passkey (\d{6}) \(yes\/no\)/))) {
            ask("confirm", m[1])
        } else if (/(Accept pairing|Authorize service \S+) \(yes\/no\)/.test(buffer)) {
            ask("confirm", "")
        } else if (buffer.includes("Enter PIN code:")) {
            ask("pin", "")
        } else if (buffer.includes("Enter passkey (number")) {
            ask("passkey", "")
        } else if ((m = buffer.match(/\[agent\] (?:PIN code|Passkey): (\d+)\s/))) {
            ask("show", m[1])
        }
    }

    function ask(kind, value) {
        prompt = kind
        code = value
        buffer = ""
    }

    Process {
        id: proc
        command: ["bluetoothctl"]
        stdinEnabled: true
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => root.read(data)
        }
        onExited: {
            if (root.status === "pairing")
                root.fail("Stopped")
        }
    }

    Timer {
        interval: 600
        repeat: true
        running: root.busy && root.queue.length > 0
        onTriggered: {
            proc.write(root.queue[0] + "\n")
            root.queue = root.queue.slice(1)
        }
    }

    Timer {
        interval: 60000
        running: root.busy
        onTriggered: root.fail("Timed out")
    }

    Timer {
        id: finish
        interval: 1000
        onTriggered: {
            proc.write("quit\n")
            if (root.device)
                root.device.connect()
        }
    }
}
