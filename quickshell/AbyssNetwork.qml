pragma Singleton

import Quickshell
import Quickshell.Networking
import QtQuick

Singleton {
    id: root

    // device type numbers as Quickshell reports them on this machine
    readonly property int typeWifi: 1
    readonly property int typeWired: 2

    // swap for "ethernet" once that icon file exists
    readonly property string ethernetIcon: "network"

    readonly property var devices: Networking.devices.values
    readonly property var wifiDevice: deviceOfType(typeWifi)
    readonly property var wiredDevice: deviceOfType(typeWired)
    readonly property bool wifiOn: Networking.wifiEnabled

    readonly property bool wiredConnected: !!wiredDevice && wiredDevice.connected
    readonly property bool wifiConnected: !!wifiDevice && wifiDevice.connected
    readonly property var activeNetwork: findActiveNetwork()
    readonly property real signal: activeNetwork ? activeNetwork.signalStrength : 0
    readonly property string networkName: activeNetwork ? activeNetwork.name : ""
    readonly property real linkSpeed: wiredDevice ? wiredDevice.linkSpeed : 0

    // wired, wifi, wifiIdle (radio on but not connected) or none
    readonly property string kind: wiredConnected ? "wired" : (wifiConnected ? "wifi" : ((!!wifiDevice && wifiOn) ? "wifiIdle" : "none"))
    readonly property bool connected: kind === "wired" || kind === "wifi"

    readonly property string iconName: kind === "wired" ? ethernetIcon : (kind === "wifi" ? (signal * 100 >= AbyssSettings.wifiWeakPercent ? "wifi-full" : "wifi-weak") : (kind === "wifiIdle" ? "wifi-none" : "network"))
    readonly property color tone: connected ? Theme.wifiConnected : Theme.accent

    readonly property string summary: kind === "wired" ? (linkSpeed > 0 ? "Ethernet  ·  " + linkSpeed + " Mb/s" : "Ethernet") : (kind === "wifi" ? networkName : (kind === "wifiIdle" ? "Wi-Fi on, not connected" : (wifiOn ? "No connection" : "Wi-Fi is off")))

    // networks in display order, the order only changes when networks come, go or connect
    property var nearby: []

    // the network whose join panel is open, null when none is
    property var pending: null

    function deviceOfType(type) {
        const list = devices
        for (let i = 0; i < list.length; i++) {
            if (list[i].type === type)
                return list[i]
        }
        return null
    }

    function findActiveNetwork() {
        if (!wifiDevice)
            return null
        const nets = wifiDevice.networks.values
        for (let i = 0; i < nets.length; i++) {
            if (nets[i].connected)
                return nets[i]
        }
        return null
    }

    // open, owe (encrypted but no password), psk (password) or unsupported (enterprise, wep, unknown)
    function joinKind(n) {
        if (!n)
            return "unsupported"
        const s = n.security
        if (s === WifiSecurityType.Open)
            return "open"
        if (s === WifiSecurityType.Owe)
            return "owe"
        if (s === WifiSecurityType.Wpa2Psk || s === WifiSecurityType.WpaPsk || s === WifiSecurityType.Sae)
            return "psk"
        return "unsupported"
    }

    function needsPassword(n) {
        if (!n)
            return false
        const k = joinKind(n)
        return k === "psk" || k === "unsupported"
    }

    function setWifi(on) {
        Networking.wifiEnabled = on
    }

    function setScanning(on) {
        if (wifiDevice)
            wifiDevice.scannerEnabled = on
    }

    // saved networks connect straight away, new ones go through the join panel
    function connectNetwork(n) {
        if (n && n.known && !n.connected)
            n.connect()
    }

    function forgetNetwork(n) {
        if (n && n.known)
            n.forget()
    }

    function toggleJoin(n) {
        pending = (pending === n) ? null : n
    }

    function beginJoin(n) {
        pending = n
    }

    function cancelJoin() {
        pending = null
    }

    // the password goes straight into the call and is never logged or kept here
    function joinWithPassword(n, pw) {
        if (n && !n.known && !n.connected && joinKind(n) === "psk" && pw.length >= 8)
            n.connectWithPsk(pw)
    }

    function joinOpen(n) {
        const k = n ? joinKind(n) : ""
        if (n && !n.known && !n.connected && (k === "open" || k === "owe"))
            n.connect()
    }

    // drops vanished networks right away, the debounced rebuild only adds and sorts
    function prune() {
        if (!wifiDevice)
            return

        const vals = wifiDevice.networks.values
        const present = []
        for (let i = 0; i < vals.length; i++)
            present.push(vals[i])

        const kept = nearby.filter(n => n && present.indexOf(n) >= 0)
        if (kept.length !== nearby.length)
            setNearby(kept)

        if (pending && present.indexOf(pending) < 0)
            pending = null
    }

    function setNearby(list) {
        if (list.length === nearby.length && list.every((n, i) => n === nearby[i]))
            return
        nearby = list
    }

    function rebuild() {
        if (!wifiDevice) {
            pending = null
            setNearby([])
            return
        }

        const vals = wifiDevice.networks.values
        const present = []
        for (let i = 0; i < vals.length; i++) {
            if (vals[i].name !== "")
                present.push(vals[i])
        }

        // close the join panel when its network disappears
        if (pending && present.indexOf(pending) < 0)
            pending = null

        // keep the existing order so rows never jump under the pointer
        const kept = nearby.filter(n => present.indexOf(n) >= 0)
        const fresh = present.filter(n => kept.indexOf(n) < 0)
        fresh.sort((a, b) => (a.known !== b.known) ? (a.known ? -1 : 1) : b.signalStrength - a.signalStrength)

        const ordered = kept.concat(fresh)
        setNearby(ordered.filter(n => n.connected).concat(ordered.filter(n => !n.connected)))
    }

    onWifiDeviceChanged: rebuild()
    onActiveNetworkChanged: rebuild()

    // scan results arrive in bursts, so wait for them to settle before rebuilding
    Timer {
        id: rebuildTimer
        interval: 500
        onTriggered: root.rebuild()
    }

    Connections {
        target: root.wifiDevice ? root.wifiDevice.networks : null
        ignoreUnknownSignals: true

        function onValuesChanged() {
            root.prune()
            rebuildTimer.restart()
        }
    }
}
