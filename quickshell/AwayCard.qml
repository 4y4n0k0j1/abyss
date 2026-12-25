import Quickshell
import Quickshell.Io
import QtQuick

Rectangle {
    id: root

    property var failures: []
    property var items: []
    readonly property real lockedAt: Date.now()
    property real now: Date.now()

    readonly property var missed: items.filter(i => i.time >= lockedAt)
    readonly property int minutes: Math.max(0, Math.floor((now - lockedAt) / 60000))

    function span(m) {
        if (m < 1) return "under a minute"
        return m < 60 ? m + " min" : Math.floor(m / 60) + " h " + (m % 60) + " min"
    }

    width: 300
    height: content.height + 32
    radius: 18
    color: Theme.capsule
    visible: AbyssSettings.lockShowAway

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.now = Date.now()
    }

    FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/abyss-notifs.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const d = JSON.parse(text())
                root.items = (Array.isArray(d) ? d : []).slice(0, 50).map(i => ({
                    app: String(i.app || "").slice(0, 40),
                    title: String(i.title || "").slice(0, 120),
                    time: Number(i.time) || 0
                }))
            } catch (e) {
                console.warn("abyss away: bad notification file")
            }
        }
    }

    Column {
        id: content
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 8

        Text {
            text: "While you were away"
            color: Theme.text
            font.pixelSize: 16
            font.weight: Font.DemiBold
        }

        Text {
            text: "Locked for " + root.span(root.minutes)
            color: Theme.muted
            font.pixelSize: 13
        }

        Text {
            visible: root.failures.length > 0
            text: "Wrong password attempts: " + root.failures.length
            color: Theme.danger
            font.pixelSize: 13
        }

        Text {
            text: "Notifications: " + root.missed.length
            color: Theme.muted
            font.pixelSize: 13
        }

        Repeater {
            model: root.missed.slice(0, 4)

            Text {
                required property var modelData
                width: content.width
                text: modelData.app + " · " + modelData.title
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.text
                font.pixelSize: 13
            }
        }
    }
}
