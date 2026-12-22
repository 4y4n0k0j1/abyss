pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick

Singleton {
    id: root

    readonly property int pluggedMode: PowerProfile.Balanced
    readonly property int batteryMode: PowerProfile.PowerSaver
    readonly property string summary: AbyssSettings.powerAutoSwitch ? "Auto: balanced on charger, saver on battery" : "Auto mode is off"
    readonly property bool onBattery: UPower.onBattery
    property bool armed: false

    // the first seconds carry startup data, not a real plug event
    Timer {
        interval: 5000
        running: true
        onTriggered: root.armed = true
    }

    onOnBatteryChanged: if (armed && AbyssSettings.powerAutoSwitch) PowerProfiles.profile = onBattery ? batteryMode : pluggedMode
}
