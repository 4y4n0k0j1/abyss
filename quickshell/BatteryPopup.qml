import QtQuick
import QtQuick.Layouts

PopupFrame {
    id: popup

    property string openCell: ""
    onOpenedChanged: if (!opened) openCell = ""

    RowLayout {
        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: AbyssBattery.percent + "%"
            color: Theme.text
            font.pixelSize: 26
            font.weight: Font.DemiBold
        }

        Text {
            text: AbyssBattery.status
            color: Theme.muted
            font.pixelSize: 12
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 6
        radius: 3
        color: Theme.track

        Rectangle {
            width: parent.width * Math.max(0, Math.min(100, AbyssBattery.percent)) / 100
            height: parent.height
            radius: parent.radius
            color: AbyssBattery.percent < AbyssSettings.batteryLowPercent ? Theme.danger : Theme.accent
        }
    }

    StatRow {
        label: "Health"
        value: AbyssBattery.health < 0 ? "Not reported" : AbyssBattery.health + "%"
        tone: AbyssBattery.health >= 0 && AbyssBattery.health < 50 ? Theme.danger : Theme.text
    }

    StatRow {
        label: "Energy"
        value: AbyssBattery.energy.toFixed(1) + " of " + AbyssBattery.capacity.toFixed(1) + " Wh"
    }

    StatRow {
        label: "Power"
        value: AbyssBattery.watts > 0 ? AbyssBattery.watts.toFixed(1) + " W" : "Idle"
    }

    EcoToggle {}

    ModeSwitcher {}

    Text {
        Layout.fillWidth: true
        text: AbyssPowerAuto.summary
        color: Theme.muted
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    Repeater {
        model: AbyssBattery.cells

        BatteryCell {
            required property var modelData
            required property int index
            dev: modelData
            title: "Battery " + (index + 1)
            expanded: popup.openCell === modelData.nativePath
            onToggled: popup.openCell = expanded ? "" : modelData.nativePath
        }
    }
}
