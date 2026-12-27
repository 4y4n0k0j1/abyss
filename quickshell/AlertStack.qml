import QtQuick
import QtQuick.Layouts

Column {
    id: stack

    readonly property bool ports: AbyssPorts.toastOpen && !AbyssDashboard.open
    readonly property var device: AbyssUsb.pending.find(d => d.input) || AbyssUsb.pending[0] || null
    readonly property bool busy: AbyssGuard.toastOpen || ports || AbyssPowerCut.toastOpen || device !== null

    visible: busy
    spacing: 8

    component Title: Text {
        color: Theme.text
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }

    component Line: Text {
        Layout.fillWidth: true
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: Theme.text
        font.pixelSize: 12
    }

    component Action: Rectangle {
        id: button
        property string label: ""
        property color tone: Theme.text
        signal pressed()
        implicitWidth: caption.implicitWidth + 20
        implicitHeight: 26
        radius: 13
        color: area.containsMouse ? Theme.track : Theme.capsule

        Text {
            id: caption
            anchors.centerIn: parent
            text: button.label
            color: button.tone
            font.pixelSize: 12
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.pressed()
        }
    }

    ToastCard {
        id: guard
        width: stack.width
        shown: AbyssGuard.toastOpen
        urgent: true

        Title { text: "Check before you paste" }
        Line { text: AbyssGuard.reasons.map(r => AbyssGuard.labels[r]).join("\n") }
        RowLayout {
            Action { label: "Clear clipboard"; tone: Theme.danger; onPressed: AbyssGuard.clear() }
            Action { label: "Dismiss"; onPressed: AbyssGuard.dismiss() }
        }

        Timer {
            interval: Math.max(5, AbyssSettings.pasteGuardToastSeconds) * 1000
            running: guard.shown && !guard.hovered
            onTriggered: AbyssGuard.toastOpen = false
        }
    }

    ToastCard {
        id: port
        width: stack.width
        shown: stack.ports
        urgent: true

        Title { text: "New port open to the network" }
        Repeater {
            model: AbyssPorts.alerts.slice(0, 3)

            RowLayout {
                id: entry
                required property var modelData
                Layout.fillWidth: true

                Line { text: entry.modelData.name + "  " + entry.modelData.proto + " " + entry.modelData.port }
                Action { label: "Trust"; tone: Theme.accent; onPressed: AbyssPorts.setTrust(entry.modelData.key, true) }
            }
        }
        Line {
            visible: AbyssPorts.alerts.length > 3
            text: "and " + (AbyssPorts.alerts.length - 3) + " more"
        }
        RowLayout {
            Action {
                label: "Review in sidebar"
                onPressed: {
                    AbyssPorts.toastOpen = false
                    AbyssDashboard.open = true
                }
            }
            Action { label: "Dismiss"; onPressed: AbyssPorts.toastOpen = false }
        }

        Timer {
            interval: Math.max(5, AbyssSettings.portToastSeconds) * 1000
            running: port.shown && !port.hovered
            onTriggered: AbyssPorts.toastOpen = false
        }
    }

    ToastCard {
        id: cut
        width: stack.width
        shown: AbyssPowerCut.toastOpen
        onShownChanged: forecast.now = new Date()

        Title { text: AbyssPowerCut.active ? "Power cut" : "Charger stopped. Power cut?" }
        BatteryForecast {
            id: forecast
            font.pixelSize: 12
        }
        RowLayout {
            Action {
                visible: !AbyssPowerCut.active
                label: "Yes, power cut"
                tone: Theme.accent
                onPressed: AbyssPowerCut.confirm()
            }
            Action {
                label: AbyssPowerCut.active ? "Not a power cut" : "No, I unplugged"
                onPressed: AbyssPowerCut.reject()
            }
        }

        Timer {
            interval: 12000
            running: cut.shown && AbyssPowerCut.active && !cut.hovered
            onTriggered: AbyssPowerCut.toastOpen = false
        }
    }

    ToastCard {
        id: usb
        width: stack.width
        shown: stack.device !== null
        urgent: stack.device !== null && stack.device.input

        Title { text: stack.device && stack.device.disguised ? "Warning: storage that can also type" : "New USB device" }
        Line { text: stack.device ? stack.device.name : "" }
        Line {
            color: Theme.muted
            text: stack.device ? stack.device.kind + (AbyssUsb.pending.length > 1 ? "  ·  " + (AbyssUsb.pending.length - 1) + " more waiting" : "") : ""
        }
        RowLayout {
            Action { label: "Trust"; tone: Theme.accent; onPressed: AbyssUsb.trust(stack.device) }
            Action { label: "Dismiss"; onPressed: AbyssUsb.dismiss(stack.device.key) }
        }

        Timer {
            interval: Math.max(5, AbyssSettings.usbToastSeconds) * 1000
            running: usb.shown && !usb.urgent && !usb.hovered
            repeat: true
            onTriggered: AbyssUsb.dismiss(stack.device.key)
        }
    }
}
