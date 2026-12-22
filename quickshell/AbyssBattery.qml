pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick

Singleton {
    id: root

    readonly property var cells: UPower.devices.values.filter(d => d.isLaptopBattery)
    readonly property var total: UPower.displayDevice
    readonly property bool ready: cells.length > 0

    readonly property int percent: ready ? Math.round(total.percentage * 100) : 0
    readonly property real energy: ready ? total.energy : 0
    readonly property real capacity: ready ? total.energyCapacity : 0
    readonly property real watts: ready ? Math.abs(total.changeRate) : 0
    readonly property int health: combinedHealth(cells)
    readonly property string status: ready ? describe(total) : "Reading battery"

    function combinedHealth(list) {
        let full = 0
        let design = 0
        for (const d of list) {
            if (!d.healthSupported || d.healthPercentage <= 0)
                continue
            full += d.energyCapacity
            design += d.energyCapacity * 100 / d.healthPercentage
        }
        return design > 0 ? Math.round(full * 100 / design) : -1
    }

    function duration(seconds) {
        if (seconds <= 0)
            return ""
        const minutes = Math.round(seconds / 60)
        const h = Math.floor(minutes / 60)
        const m = minutes % 60
        return h > 0 ? h + " h " + m + " min" : m + " min"
    }

    function describe(d) {
        if (d.state === UPowerDeviceState.Charging) {
            const t = duration(d.timeToFull)
            return t ? "Full in " + t : "Charging"
        }
        if (d.state === UPowerDeviceState.Discharging) {
            const t = duration(d.timeToEmpty)
            return t ? t + " left" : "On battery"
        }
        if (d.state === UPowerDeviceState.FullyCharged)
            return "Fully charged"
        if (d.state === UPowerDeviceState.PendingCharge)
            return "Waiting to charge"
        return "Unknown"
    }
}
