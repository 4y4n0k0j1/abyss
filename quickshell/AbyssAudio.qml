pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property bool ready: !!audio
    readonly property real volume: ready ? audio.volume : 0
    readonly property bool muted: ready ? audio.muted : false
    readonly property string deviceName: sink ? (sink.description || sink.name) : ""

    function setVolume(v) {
        if (!ready)
            return
        audio.volume = Math.max(0, Math.min(AbyssSettings.volumeMaxPercent / 100, v))
    }

    function nudge(delta) {
        setVolume(volume + delta)
    }

    function toggleMute() {
        if (ready)
            audio.muted = !audio.muted
    }

    // without this the node's volume and mute values are not kept up to date
    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }
}
