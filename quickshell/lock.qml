import Quickshell
import Quickshell.Wayland
import QtQuick

ShellRoot {
    id: root

    readonly property bool secured: sessionLock.secure
    onSecuredChanged: if (secured && Quickshell.env("ABYSS_LOCK_THEN") === "suspend")
        Quickshell.execDetached(["systemctl", "suspend"])

    function release() {
        sessionLock.locked = false
        quitter.start()
    }

    LockAuth {
        id: lockAuth
        onUnlocked: root.release()
    }

    WlSessionLock {
        id: sessionLock
        locked: true

        WlSessionLockSurface {
            color: "black"

            LockContent {
                anchors.fill: parent
                auth: lockAuth
            }
        }
    }

    // gives the compositor time to receive the unlock before we exit
    Timer {
        id: quitter
        interval: 300
        onTriggered: Qt.quit()
    }
}
