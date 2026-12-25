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
        text: "Output"
        color: Theme.muted
        font.pixelSize: 12
    }

    Repeater {
        model: AbyssAudio.outputs

        Rectangle {
            id: choice
            required property var modelData
            readonly property bool active: !!AbyssAudio.sink && AbyssAudio.sink.id === modelData.id

            Layout.fillWidth: true
            implicitHeight: 32
            radius: 10
            color: active || area.containsMouse ? Theme.capsule : "transparent"

            Text {
                anchors.verticalCenter: parent.verticalCenter
                x: 10
                width: parent.width - 20
                text: choice.modelData.description || choice.modelData.name
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: choice.active ? Theme.accent : Theme.text
                font.pixelSize: 12
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: AbyssAudio.setOutput(choice.modelData)
            }
        }
    }
}
