import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects

Item {
    id: root

    property string own: ""
    property bool ownFailed: false
    readonly property string chosen: own !== "" && !ownFailed ? own : AbyssSettings.wallpaperPath

    function url(path) {
        let p = String(path || "").trim()
        if (p.startsWith("~/"))
            p = Quickshell.env("HOME") + p.slice(1)
        return p.startsWith("/") ? "file://" + p.split("/").map(encodeURIComponent).join("/") : ""
    }

    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/abyss/lock-wallpaper.txt"
        printErrors: false
        onLoaded: root.own = text().trim()
    }

    Image {
        anchors.fill: parent
        source: root.url(root.chosen)
        sourceSize.width: 800
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        onStatusChanged: if (status === Image.Error && root.chosen === root.own) root.ownFailed = true
        layer.enabled: status === Image.Ready
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: 1.0
            blurMax: 48
            autoPaddingEnabled: false
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.55
    }
}
