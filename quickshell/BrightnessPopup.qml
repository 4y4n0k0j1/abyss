import QtQuick
import QtQuick.Layouts

PopupFrame {
    // the real value may have changed outside the shell, so read it again on open
    onOpenedChanged: {
        if (opened)
            AbyssBrightness.refresh()
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        StatusIcon {
            name: "brightness"
            color: Theme.accent
            size: 22
        }

        Text {
            Layout.fillWidth: true
            text: "Brightness"
            color: Theme.text
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Text {
            text: Math.round(AbyssBrightness.level * 100) + "%"
            color: Theme.text
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }

    VolumeSlider {
        Layout.fillWidth: true
        value: AbyssBrightness.level
        maxValue: 1
        wheelStep: AbyssBrightness.step
        onMoved: function (v) {
            AbyssBrightness.setLevel(v)
        }
    }

    Text {
        visible: AbyssBrightness.writeFailed
        Layout.fillWidth: true
        text: "Could not change brightness"
        color: Theme.danger
        font.pixelSize: 12
    }
}
