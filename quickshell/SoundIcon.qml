import QtQuick

StatusIcon {
    name: AbyssAudio.muted ? "volume-muted" : (AbyssAudio.volume <= 0 ? "volume-off" : (AbyssAudio.volume <= 0.5 ? "volume-low" : "volume-high"))
    color: AbyssAudio.muted ? Theme.muted : Theme.text

    onMiddleClicked: AbyssAudio.toggleMute()

    onWheeled: function (steps) {
        AbyssAudio.nudge(steps * AbyssSettings.volumeStep / 100)
    }
}
