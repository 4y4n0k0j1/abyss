import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

Item {
    id: root

    required property var modelData
    readonly property var dev: modelData
    readonly property bool active: dev ? dev.connected : false
    readonly property bool busy: dev ? (dev.state === BluetoothDeviceState.Connecting
        || dev.state === BluetoothDeviceState.Disconnecting) : false
    property bool tried: false
    property bool failed: false
    property bool armed: false

    height: 32

    onBusyChanged: {
        if (!busy && tried) {
            failed = !active
            tried = false
        }
    }

    Timer {
        interval: 3000
        running: root.armed
        onTriggered: root.armed = false
    }

    HoverHandler {
        id: hover
        onHoveredChanged: if (!hovered) root.armed = false
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: hover.hovered ? Theme.capsule : "transparent"
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.busy)
                return
            root.failed = false
            root.tried = true
            AbyssBluetooth.toggleDevice(root.dev)
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        spacing: 8

        StatusIcon {
            name: AbyssBluetooth.iconFor(root.dev ? root.dev.icon : "")
            color: root.active ? Theme.bluetoothConnected : Theme.muted
            size: 16
        }

        Text {
            Layout.fillWidth: true
            text: root.dev ? root.dev.name : ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.text
            font.pixelSize: 13
        }

        Text {
            visible: root.active && root.dev.batteryAvailable
            text: visible ? Math.round(root.dev.battery * 100) + "%" : ""
            color: Theme.text
            font.pixelSize: 11
        }

        Text {
            visible: !hover.hovered
            text: root.busy ? "…" : root.active ? "Connected" : root.failed ? "Failed" : ""
            color: root.failed && !root.active ? Theme.danger : Theme.muted
            font.pixelSize: 11
        }

        Text {
            visible: hover.hovered
            text: root.armed ? "Forget?" : "✕"
            color: root.armed ? Theme.danger : Theme.muted
            font.pixelSize: 12

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.armed)
                        AbyssBluetooth.forget(root.dev)
                    else
                        root.armed = true
                }
            }
        }
    }
}
