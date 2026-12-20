pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

    // true while the orb should be on screen
    property bool open: false

    // what has been typed while the orb is open, it starts empty every time
    property string query: ""
    readonly property var results: AbyssApps.search(query)
    onOpenChanged: query = ""

    // where the orb leaves from, the island window fills these with the pill centre
    property real originX: 40
    property real originY: 450
    property real originSize: 40

    // settings are clamped here so a bad value in the file can never break the screen
    readonly property real sizePercent: Math.max(20, Math.min(95, AbyssSettings.orbSizePercent))
    readonly property int growMs: Math.max(100, Math.min(3000, AbyssSettings.orbGrowMs))
    readonly property real morph: Math.max(0, Math.min(3, AbyssSettings.orbMorph))
    readonly property int speed: Math.max(1, Math.min(4, Math.round(AbyssSettings.orbSpeed)))
    readonly property real backdrop: Math.max(0, Math.min(0.9, AbyssSettings.orbBackdrop))
    readonly property string auraColor: AbyssSettings.orbAuraColor
    readonly property string rimColor: AbyssSettings.orbRimColor

    function toggle() {
        open = !open
    }

    function show() {
        open = true
    }

    function close() {
        open = false
    }
}
