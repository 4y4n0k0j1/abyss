import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property bool opened: false
    readonly property bool hovered: hover.hovered

    width: AbyssSettings.popupWidth
    height: content.implicitHeight + 28

    opacity: opened ? 1 : 0
    visible: opacity > 0
    scale: opened ? 1 : 0.96
    transformOrigin: Item.Left

    Behavior on opacity {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Qt.rgba(0, 0, 0, 0.88)
        border.width: 1
        border.color: Theme.capsule
    }

    HoverHandler {
        id: hover
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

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
}
