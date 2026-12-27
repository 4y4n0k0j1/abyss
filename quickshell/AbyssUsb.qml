pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/abyss"
    property bool loaded: false
    property var trusted: ({})
    property var pending: []

    function clean(value) {
        return String(value || "").replace(/_/g, " ").slice(0, 60)
    }

    function read(block) {
        const p = {}
        for (const line of block.split("\n")) {
            const at = line.indexOf("=")
            if (at > 0)
                p[line.slice(0, at)] = line.slice(at + 1)
        }
        if (p.ACTION !== "add" || p.DEVTYPE !== "usb_device")
            return

        const faces = (p.ID_USB_INTERFACES || "").split(":").filter(f => f.length === 6)
        const has = prefix => faces.some(f => f.startsWith(prefix))
        const kinds = []
        if (faces.some(f => f.startsWith("03") && f.endsWith("01")))
            kinds.push("Keyboard")
        else if (has("03"))
            kinds.push("Input device, may type or click")
        if (has("08"))
            kinds.push("Storage")
        if (has("02") || has("e0"))
            kinds.push("Network or wireless")
        if (has("01"))
            kinds.push("Audio")
        if (has("0e"))
            kinds.push("Camera")

        const key = [p.ID_VENDOR_ID, p.ID_MODEL_ID, p.ID_SERIAL_SHORT || "", faces.join(",")].join(":")
        if (trusted[key] || pending.some(d => d.key === key))
            return

        pending = pending.concat([{
            key: key,
            name: clean(p.ID_VENDOR_FROM_DATABASE || p.ID_VENDOR) + " " + clean(p.ID_MODEL),
            kind: kinds.join(" + ") || "Other device",
            input: has("03"),
            disguised: has("03") && has("08")
        }])
    }

    function dismiss(key) {
        pending = pending.filter(d => d.key !== key)
    }

    function save(next) {
        trusted = next
        store.setText(JSON.stringify(next))
    }

    function trust(device) {
        if (!loaded)
            return
        const next = Object.assign({}, trusted)
        next[device.key] = device.name
        save(next)
        dismiss(device.key)
    }

    function forget(key) {
        const next = Object.assign({}, trusted)
        delete next[key]
        save(next)
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", "-m", "700", stateDir])

    FileView {
        id: store
        path: root.stateDir + "/trusted-usb.json"
        onLoaded: {
            try {
                root.trusted = JSON.parse(text())
            } catch (e) {
                console.warn("abyss usb: trust file unreadable")
            }
            root.loaded = true
        }
        onLoadFailed: root.loaded = true
    }

    Process {
        running: AbyssSettings.usbSentry && root.loaded
        command: ["stdbuf", "-oL", "udevadm", "monitor", "--udev", "--property", "--subsystem-match=usb/usb_device"]
        stdout: SplitParser {
            splitMarker: "\n\n"
            onRead: data => root.read(data)
        }
        onRunningChanged: if (!running) root.pending = []
    }
}
