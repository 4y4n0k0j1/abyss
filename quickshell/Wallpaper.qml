import Quickshell
import Quickshell.Wayland
import QtQuick

Variants {
    id: root

    model: Quickshell.screens

    // a leading ~ means the home folder
    readonly property string path: {
        const p = AbyssSettings.wallpaperPath.trim()
        return p.startsWith("~/") ? (Quickshell.env("HOME") || "") + p.substring(1) : p
    }

    // only absolute paths are accepted, # and ? would otherwise cut the url short
    readonly property string imageUrl: path.startsWith("/") ? "file://" + encodeURI(path).replace(/#/g, "%23").replace(/\?/g, "%3F") : ""

    readonly property int fill: AbyssSettings.wallpaperFill === "contain" ? Image.PreserveAspectFit : (AbyssSettings.wallpaperFill === "stretch" ? Image.Stretch : Image.PreserveAspectCrop)

    delegate: PanelWindow {
        id: win

        required property var modelData

        screen: modelData
        color: "black"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "abyss-wallpaper"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        anchors {
            left: true
            right: true
            top: true
            bottom: true
        }

        // decode no larger than the screen needs so big pictures stay cheap in memory
        readonly property real bound: Math.max(modelData.width, modelData.height) * modelData.devicePixelRatio

        Image {
            anchors.fill: parent
            source: root.imageUrl
            fillMode: root.fill
            sourceSize: Qt.size(win.bound, win.bound)
            asynchronous: true
            cache: false
            autoTransform: true
            retainWhileLoading: true
            smooth: true
        }
    }
}
