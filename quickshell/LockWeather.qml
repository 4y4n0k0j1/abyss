import Quickshell
import Quickshell.Io
import QtQuick

Row {
    id: root

    property var info: null
    spacing: 12
    visible: info !== null && AbyssSettings.lockShowWeather

    function num(v) {
        return typeof v === "number" && isFinite(v) && Math.abs(v) < 150 ? Math.round(v) + "°" : "--°"
    }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/abyss/weather.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const d = JSON.parse(text())
                root.info = d && typeof d === "object" ? d : null
            } catch (e) {
                console.warn("abyss lock: bad weather cache")
            }
        }
    }

    AbyssIcon {
        anchors.verticalCenter: parent.verticalCenter
        width: 44
        height: 44
        name: root.info ? WeatherIcons.nameFor(Number(root.info.code), root.info.day === true) : ""
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            text: root.info ? root.num(root.info.temperature) + "  " + String(root.info.condition).slice(0, 40) : ""
            textFormat: Text.PlainText
            color: Theme.text
            font.pixelSize: 20
        }

        Text {
            text: root.info ? (AbyssSettings.lockShowCity ? String(root.info.place).slice(0, 60) + " · " : "") + "H " + root.num(root.info.high) + "  L " + root.num(root.info.low) : ""
            textFormat: Text.PlainText
            color: Theme.muted
            font.pixelSize: 13
        }

        Text {
            readonly property real chance: root.info ? Number(root.info.rain) || 0 : 0
            visible: chance >= 50 && Date.now() - Number(root.info.saved) < 10800000
            text: "Rain likely · " + Math.round(chance) + "%"
            color: Theme.accent
            font.pixelSize: 13
        }

        Text {
            readonly property real saved: root.info ? Number(root.info.saved) || 0 : 0
            visible: saved > 0 && Date.now() - saved > 10800000
            text: "Last updated " + Qt.formatDateTime(new Date(saved), "d MMM HH:mm")
            color: Theme.muted
            font.pixelSize: 11
        }
    }
}
