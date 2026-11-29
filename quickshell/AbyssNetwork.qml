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

    function setWifi(on) {
        Networking.wifiEnabled = on
    }
}
