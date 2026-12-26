pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property color text: "#f2f2f2"
    readonly property color muted: Qt.rgba(1, 1, 1, 0.5)
    readonly property color danger: "#ff4d4d"
    readonly property color warning: "#ffb020"
    readonly property color wifiConnected: "#4cd964"
    readonly property color bluetoothConnected: "#4d9dff"
    readonly property color track: Qt.rgba(1, 1, 1, 0.16)
    readonly property color capsule: Qt.rgba(1, 1, 1, AbyssSettings.capsuleOpacity)
    readonly property color accent: AbyssSettings.colorMode === "dynamic" ? dynamicAccent : AbyssSettings.accentColor

    // placeholder until the wallpaper color piece exists
    readonly property color dynamicAccent: AbyssSettings.accentColor
}
