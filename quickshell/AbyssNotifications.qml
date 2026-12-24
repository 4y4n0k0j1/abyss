pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    property var history: []
    property bool dnd: false
    property int serial: 0

    function clear() {
        for (const item of root.history)
            if (item.live) item.live.dismiss()
        root.history = []
    }
    readonly property int maxItems: 50
    signal arrived(var item)

    function share() {
        shared.setText(JSON.stringify(history.map(i => ({ app: i.app, title: i.summary, time: i.time }))))
    }

    onHistoryChanged: share()
    Component.onCompleted: share()

    FileView {
        id: shared
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/abyss-notifs.json"
        preload: false
    }

    // other apps and websites control this text, so strip and cap it
    function clean(text, max) {
        return String(text || "").replace(/<[^>]*>/g, "").replace(/[\u0000-\u0008\u000B-\u001F\u007F]/g, "").slice(0, max)
    }

    function localImage(source) {
        const s = String(source || "")
        return /^(image:\/\/|file:\/\/|\/)/.test(s) ? s : ""
    }

    NotificationServer {
        actionsSupported: true
        imageSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        bodyHyperlinksSupported: false
        bodyImagesSupported: false
        keepOnReload: false

        onNotification: n => {
            n.tracked = true
            const item = {
                uid: ++root.serial,
                app: root.clean(n.appName, 40) || "Unknown",
                summary: root.clean(n.summary, 120),
                body: root.clean(n.body, 500),
                icon: root.clean(n.appIcon, 256),
                image: root.localImage(n.image),
                critical: n.urgency === NotificationUrgency.Critical,
                timeout: n.expireTimeout,
                actions: n.actions.slice(0, 4).map(a => ({ id: a.identifier, text: root.clean(a.text, 24) })),
                time: Date.now(),
                live: n
            }
            n.closed.connect(() => item.live = null)
            const next = [item].concat(root.history)
            for (const old of next.splice(root.maxItems))
                if (old.live) old.live.dismiss()
            root.history = next
            if (!root.dnd || item.critical)
                root.arrived(item)
        }
    }
}
