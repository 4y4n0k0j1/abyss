import Quickshell
import Quickshell.Widgets
import QtQuick

Rectangle {
    id: root

    required property var auth
    signal escaped()
    color: "black"

    LockBackground {
        anchors.fill: parent
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Item {
        id: side
        width: parent.width * 0.3
        height: parent.height

        Column {
            anchors.centerIn: parent
            width: parent.width - 64
            spacing: 18

            ClippingRectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 140
                height: 140
                radius: 70
                color: Theme.capsule

                Image {
                    anchors.fill: parent
                    source: "file://" + Quickshell.env("HOME") + "/.face"
                    sourceSize: Qt.size(280, 280)
                    fillMode: Image.PreserveAspectCrop
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Quickshell.env("USER")
                color: Theme.text
                font.pixelSize: 20
                font.weight: Font.DemiBold
            }

            Rectangle {
                width: parent.width
                height: 42
                radius: 21
                color: Theme.capsule
                opacity: input.text !== "" || root.auth.busy ? 1 : 0

                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.margins: 12
                    focus: true
                    readOnly: root.auth.busy
                    echoMode: TextInput.Password
                    color: Theme.text
                    font.pixelSize: 15
                    horizontalAlignment: TextInput.AlignHCenter
                    clip: true
                    onAccepted: {
                        root.auth.submit(text)
                        text = ""
                    }
                    Keys.onEscapePressed: text !== "" ? text = "" : root.escaped()
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.auth.busy ? "Checking" : root.auth.message
                color: root.auth.busy ? Theme.muted : Theme.danger
                font.pixelSize: 13
            }
        }
    }

    DayRing {
        id: ring
        x: side.width + (parent.width - side.width - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        date: clock.date

        Column {
            anchors.centerIn: parent
            spacing: 6

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.date, "HH:mm")
            color: Theme.text
            font.pixelSize: 96
            font.weight: Font.Light
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(clock.date, "dddd, d MMMM")
            color: Theme.muted
            font.pixelSize: 20
        }
    }
    }

    BatteryForecast {
        anchors.top: ring.bottom
        anchors.horizontalCenter: ring.horizontalCenter
        now: clock.date
    }

    AwayCard {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 20
        failures: root.auth.failures || []
    }

    LockMedia {
        anchors.left: side.right
        anchors.bottom: parent.bottom
        anchors.margins: 20
    }

    LockWeather {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 20
    }

    LockNote {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 20
        anchors.bottomMargin: 48
    }

    Text {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 20
        text: "Trouble? Ctrl+Alt+F3"
        color: Theme.muted
        font.pixelSize: 12
    }
}
