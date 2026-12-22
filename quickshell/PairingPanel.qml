import QtQuick
import QtQuick.Layouts

ColumnLayout {
    visible: AbyssPairing.status !== ""
    spacing: 6

    component Action: Text {
        signal clicked
        color: Theme.accent
        font.pixelSize: 12
        font.weight: Font.DemiBold

        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    Text {
        Layout.fillWidth: true
        text: AbyssPairing.status === "done" ? "Paired"
            : AbyssPairing.status === "failed" ? "Failed: " + AbyssPairing.message
            : AbyssPairing.prompt === "confirm" ? "Does the device show this code?"
            : AbyssPairing.prompt === "show" ? "Type this on the device"
            : AbyssPairing.prompt !== "" ? "Enter the device's code"
            : "Pairing…"
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: AbyssPairing.status === "failed" ? Theme.danger : Theme.text
        font.pixelSize: 12
    }

    Text {
        visible: AbyssPairing.code !== "" && AbyssPairing.busy
        text: AbyssPairing.code
        color: Theme.text
        font.pixelSize: 22
        font.letterSpacing: 4
    }

    TextInput {
        id: field
        readonly property bool wanted: AbyssPairing.prompt === "pin" || AbyssPairing.prompt === "passkey"
        visible: wanted
        Layout.fillWidth: true
        color: Theme.text
        font.pixelSize: 18
        maximumLength: 16
        onWantedChanged: {
            text = ""
            if (wanted)
                Qt.callLater(() => field.forceActiveFocus())
        }
        onAccepted: AbyssPairing.answer(text)
    }

    RowLayout {
        spacing: 18

        Action {
            visible: AbyssPairing.prompt === "confirm"
            text: "Yes, pair"
            onClicked: AbyssPairing.answer("yes")
        }

        Action {
            text: AbyssPairing.busy ? "Cancel" : "Close"
            onClicked: AbyssPairing.cancel()
        }
    }
}
