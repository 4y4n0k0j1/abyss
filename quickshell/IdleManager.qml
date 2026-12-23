import Quickshell
import Quickshell.Wayland
import QtQuick

Scope {
    id: root

    function screen(state) {
        Quickshell.execDetached(["wlopm", state, "*"])
    }

    // a restarted shell must never leave the screen dark
    Component.onCompleted: screen("--on")

    IdleMonitor {
        enabled: AbyssSettings.idleScreenOffSeconds > 0
        timeout: AbyssSettings.idleScreenOffSeconds
        onIsIdleChanged: root.screen(isIdle ? "--off" : "--on")
    }

    IdleMonitor {
        enabled: AbyssSettings.idleLockSeconds > 0
        timeout: AbyssSettings.idleLockSeconds
        onIsIdleChanged: if (isIdle) Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/abyss-lock"])
    }
}
