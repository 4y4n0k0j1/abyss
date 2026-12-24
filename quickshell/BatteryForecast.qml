import Quickshell.Services.UPower
import QtQuick

Text {
    id: root

    property date now: new Date()

    readonly property var battery: UPower.displayDevice
    readonly property bool charging: battery.state === UPowerDeviceState.Charging
    readonly property real seconds: charging ? battery.timeToFull : battery.timeToEmpty

    function duration(s) {
        const total = Math.round(s / 60)
        const h = Math.floor(total / 60)
        const m = total % 60
        return h > 0 ? h + " h " + m + " min" : m + " min"
    }

    function forecast() {
        if (!(seconds > 0 && seconds < 172800))
            return "estimating battery time"
        const end = Qt.formatTime(new Date(now.getTime() + seconds * 1000), "HH:mm")
        return charging
            ? "about " + duration(seconds) + " to full · by " + end
            : "about " + duration(seconds) + " left · until " + end
    }

    visible: battery.ready && (charging || UPower.onBattery)
    text: visible ? forecast() : ""
    color: Theme.muted
    font.pixelSize: 16
}
