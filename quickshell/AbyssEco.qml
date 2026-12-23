pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

Singleton {
    id: root

    property bool active: false
    property bool asking: false
    property bool armed: false
    property bool announce: false
    readonly property string script: Quickshell.env("HOME") + "/.local/bin/abyss-eco"
    readonly property bool onBattery: UPower.onBattery
    readonly property bool low: AbyssBattery.ready && onBattery && AbyssBattery.percent <= AbyssSettings.ecoAutoPercent

    function run(args) {
        if (worker.running)
            return
        worker.command = [script].concat(args)
        worker.running = true
    }

    function toggle() {
        if (active)
            run(["off"])
        else
            asking = !asking
    }

    function enable(wifiOff) {
        asking = false
        run(wifiOff ? ["on", "wifi-off"] : ["on"])
    }

    function autoStart() {
        if (active)
            return
        announce = true
        enable(false)
    }

    onLowChanged: if (armed && low) autoStart()
    onOnBatteryChanged: if (armed && !onBattery && active) run(["off"])

    Timer {
        interval: 5000
        running: true
        onTriggered: {
            root.armed = true
            if (root.active && !root.onBattery)
                root.run(["off"])
            else if (root.low)
                root.autoStart()
        }
    }

    Process {
        id: worker
        onExited: status.running = true
    }

    Process {
        id: status
        running: true
        command: [root.script, "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.active = text.trim() === "on"
                if (!root.active && !root.onBattery && root.armed && AbyssSettings.powerAutoSwitch)
                    PowerProfiles.profile = AbyssPowerAuto.pluggedMode
                if (root.active && root.announce) {
                    root.announce = false
                    ask.running = true
                }
            }
        }
    }

    Process {
        id: ask
        command: ["notify-send", "-u", "critical", "-a", "Abyss", "-A", "wifi=Turn Wi-Fi off", "Extreme saver is on", "Wi-Fi stays on unless you turn it off"]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() === "wifi" && root.active) wifiOff.running = true
        }
    }

    Process {
        id: wifiOff
        command: ["nmcli", "radio", "wifi", "off"]
    }
}
