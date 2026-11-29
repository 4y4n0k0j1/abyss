import QtQuick
import QtQuick.Layouts

PopupFrame {
    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        StatusIcon {
            name: AbyssAudio.muted ? "volume-muted" : "volume-high"
            color: AbyssAudio.muted ? Theme.muted : Theme.accent
            size: 22
            onClicked: AbyssAudio.toggleMute()
        }

        Text {
            Layout.fillWidth: true
            text: "Volume"
            color: Theme.text
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Text {
            text: Math.round(AbyssAudio.volume * 100) + "%"
            color: AbyssAudio.muted ? Theme.muted : Theme.text
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }

    VolumeSlider {
        Layout.fillWidth: true
        value: AbyssAudio.volume
        maxValue: AbyssSettings.volumeMaxPercent / 100
        muted: AbyssAudio.muted
        onMoved: function (v) {
            AbyssAudio.setVolume(v)
        }
    }

    Text {
        Layout.fillWidth: true
        text: AbyssAudio.deviceName
        elide: Text.ElideRight
        color: Theme.muted
        font.pixelSize: 12
    }
}
