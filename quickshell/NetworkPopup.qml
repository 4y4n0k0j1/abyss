import QtQuick
import QtQuick.Layouts

PopupFrame {
    // scanning costs power, so it only runs while the popup is open
    onOpenedChanged: {
        AbyssNetwork.setScanning(opened)
        if (!opened)
            AbyssNetwork.cancelJoin()
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        StatusIcon {
            name: AbyssNetwork.iconName
            color: AbyssNetwork.tone
            size: 22
        }

        Text {
            Layout.fillWidth: true
            text: "Network"
            color: Theme.text
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }

    RowLayout {
        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: "Wi-Fi"
            color: Theme.text
            font.pixelSize: 13
        }

        ToggleSwitch {
            checked: AbyssNetwork.wifiOn
            onToggled: AbyssNetwork.setWifi(!AbyssNetwork.wifiOn)
        }
    }

    Text {
        Layout.fillWidth: true
        text: AbyssNetwork.summary
        elide: Text.ElideRight
        color: AbyssNetwork.connected ? Theme.text : Theme.muted
        font.pixelSize: 13
    }

    RowLayout {
        visible: AbyssNetwork.kind === "wifi"
        Layout.fillWidth: true
        spacing: 10

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 6
            radius: 3
            color: Theme.track

            Rectangle {
                width: parent.width * AbyssNetwork.signal
                height: parent.height
                radius: parent.radius
                color: Theme.wifiConnected
            }
        }

        Text {
            text: Math.round(AbyssNetwork.signal * 100) + "%"
            color: Theme.text
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
    }

    Text {
        visible: AbyssNetwork.wifiOn
        text: "Nearby networks"
        color: Theme.muted
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }

    ListView {
        id: list
        visible: AbyssNetwork.wifiOn && AbyssNetwork.nearby.length > 0
        Layout.fillWidth: true

        // 34 is one row, 32 high plus the 2 pixel gap
        Layout.preferredHeight: Math.min(contentHeight, AbyssSettings.networkListRows * 34)
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: AbyssNetwork.nearby

        delegate: NetworkRow {
            width: ListView.view.width
        }
    }

    Text {
        visible: AbyssNetwork.wifiOn && AbyssNetwork.nearby.length === 0
        text: "Searching…"
        color: Theme.muted
        font.pixelSize: 12
    }
}
