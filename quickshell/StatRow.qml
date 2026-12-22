import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root

    property string label
    property string value
    property color tone: Theme.text

    Layout.fillWidth: true

    Text {
        Layout.fillWidth: true
        text: root.label
        color: Theme.muted
        font.pixelSize: 12
    }

    Text {
        text: root.value
        color: root.tone
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }
}
