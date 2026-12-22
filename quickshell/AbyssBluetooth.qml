pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool powered: adapter ? adapter.enabled : false

    // sorted by name only, so rows never jump under the pointer
    readonly property var paired: Bluetooth.devices.values
        .filter(d => d && d.paired)
        .sort((a, b) => a.name.localeCompare(b.name))

    readonly property int connectedCount: paired.filter(d => d && d.connected).length
    readonly property color tone: !powered ? Theme.muted
        : connectedCount > 0 ? Theme.bluetoothConnected : Theme.accent
    readonly property string summary: !available ? "No adapter"
        : !powered ? "Off"
        : connectedCount > 0 ? connectedCount + " connected" : "Not connected"

    readonly property bool scanning: adapter ? adapter.discovering : false

    // unnamed devices are skipped, they would only show as addresses
    readonly property var nearby: Bluetooth.devices.values
        .filter(d => d && !d.paired && d.deviceName !== "")

    function setScanning(value) {
        if (adapter && powered)
            adapter.discovering = value === true
    }

    Timer {
        interval: 30000
        running: root.scanning
        onTriggered: root.setScanning(false)
    }

    function setPowered(value) {
        if (adapter)
            adapter.enabled = value === true
    }

    function toggleDevice(d) {
        if (!d || !powered)
            return
        if (d.connected)
            d.disconnect()
        else
            d.connect()
    }

    function forget(d) {
        if (d)
            d.forget()
    }

    function iconFor(kind) {
        const s = String(kind || "")
        if (s.startsWith("audio")) return "bt-headphones"
        if (s === "phone") return "bt-phone"
        if (s === "computer") return "bt-computer"
        if (s === "input-keyboard") return "bt-keyboard"
        if (s === "input-mouse") return "bt-mouse"
        return "bluetooth"
    }
}
