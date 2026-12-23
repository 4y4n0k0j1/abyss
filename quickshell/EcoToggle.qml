import QtQuick
import QtQuick.Layouts

ColumnLayout {
    Layout.fillWidth: true
    spacing: 6

    component Pill: Rectangle {
        property alias label: caption.text
        property bool lit: false
        signal picked()

        Layout.fillWidth: true
        implicitHeight: 30
        radius: 15
        color: lit ? Theme.wifiConnected : Theme.capsule

        Text {
            id: caption
            anchors.centerIn: parent
            color: parent.lit ? "black" : Theme.text
            font.pixelSize: 12
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.picked()
        }
    }

    Pill {
        label: AbyssEco.active ? "Extreme saver: on" : "Extreme saver: off"
        lit: AbyssEco.active
        onPicked: AbyssEco.toggle()
    }

    RowLayout {
        visible: AbyssEco.asking
        spacing: 6

        Pill {
            label: "Keep Wi-Fi"
            onPicked: AbyssEco.enable(false)
        }
        Pill {
            label: "Wi-Fi off"
            onPicked: AbyssEco.enable(true)
        }
    }
}
