import QtQuick
import QtQuick.Layouts

PopupFrame {
    onOpenedChanged: {
        if (!opened)
            AbyssPairing.cancel()
        if (!opened && AbyssBluetooth.scanning)
            AbyssBluetooth.setScanning(false)
    }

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

    PairingPanel {
        Layout.fillWidth: true
    }

    RowLayout {
        visible: AbyssBluetooth.powered
        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: "Available"
            color: Theme.muted
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }

        Text {
            text: AbyssBluetooth.scanning ? "Stop" : "Scan"
            color: Theme.accent
            font.pixelSize: 12
            font.weight: Font.DemiBold

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: AbyssBluetooth.setScanning(!AbyssBluetooth.scanning)
            }
        }
    }

    ListView {
        visible: AbyssBluetooth.powered && count > 0
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 4 * 30)
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: AbyssBluetooth.nearby

        delegate: BluetoothNearbyRow {
            width: ListView.view.width
        }
    }

    Text {
        visible: AbyssBluetooth.scanning && AbyssBluetooth.nearby.length === 0
        text: "Searching…"
        color: Theme.muted
        font.pixelSize: 12
    }
}
