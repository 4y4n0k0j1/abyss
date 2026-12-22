import QtQuick
import QtQuick.Layouts

PopupFrame {
    RowLayout {
        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: "Bluetooth"
            color: Theme.text
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        ToggleSwitch {
            checked: AbyssBluetooth.powered
            onToggled: AbyssBluetooth.setPowered(!AbyssBluetooth.powered)
        }
    }

    Text {
        text: AbyssBluetooth.summary
        color: Theme.muted
        font.pixelSize: 13
    }

    ListView {
        visible: AbyssBluetooth.powered && count > 0
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, AbyssSettings.networkListRows * 34)
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: AbyssBluetooth.paired

        delegate: BluetoothRow {
            width: ListView.view.width
        }
    }
}
