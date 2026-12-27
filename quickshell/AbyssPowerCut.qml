pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick

Singleton {
    id: root

    property string phase: "idle"
    property bool toastOpen: false
    property bool armed: false
    property bool hadWifi: false
    property bool startedEco: false
    property real since: 0
    readonly property bool onBattery: UPower.onBattery
    readonly property bool wifi: AbyssNetwork.wifiConnected
    readonly property bool active: phase === "cut"

    function confirm() {
        settle.stop()
        phase = "cut"
        toastOpen = true
        startedEco = AbyssSettings.powerCutEco && !AbyssEco.active
        if (startedEco)
            AbyssEco.autoStart()
    }

    function reject() {
        if (startedEco && AbyssEco.active)
            AbyssEco.run(["off"])
        reset()
    }

    function reset() {
        settle.stop()
        phase = "idle"
        toastOpen = false
        startedEco = false
    }

    onOnBatteryChanged: {
        if (!onBattery) {
            reset()
        } else if (armed && AbyssSettings.powerCut) {
            hadWifi = wifi
            since = Date.now()
            phase = "waiting"
            settle.restart()
        }
    }

    onWifiChanged: {
        if (!wifi && hadWifi && phase === "asking" && Date.now() - since < 60000)
            confirm()
    }

    Timer {
        interval: 5000
        running: true
        onTriggered: root.armed = true
    }

    Timer {
        id: settle
        interval: 10000
        onTriggered: {
            if (root.hadWifi && !root.wifi) {
                root.confirm()
            } else {
                root.phase = "asking"
                root.toastOpen = true
            }
        }
    }
}
