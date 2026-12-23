pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

    // true while the power menu should be on screen
    property bool open: false

    // one entry per button, in the order they appear
    // command is an argument list and never a shell string, so nothing can be injected through it
    readonly property var actions: [
        { label: "Shut down", icon: "session-shutdown", risky: true,  command: ["systemctl", "poweroff"] },
        { label: "Restart",   icon: "session-restart",  risky: true,  command: ["systemctl", "reboot"] },
        { label: "Lock",      icon: "session-lock",     risky: false, command: [Quickshell.env("HOME") + "/.local/bin/abyss-lock"] },
        { label: "Suspend",   icon: "session-suspend",  risky: false, command: [Quickshell.env("HOME") + "/.local/bin/abyss-lock", "suspend"] },
        { label: "Log out",   icon: "session-logout",   risky: true,  command: ["mmsg", "dispatch", "quit"] }
    ]

    // first harmless action, so Enter on a freshly opened menu never powers the machine off
    readonly property int safeIndex: Math.max(0, actions.findIndex(function (a) {
        return !a.risky
    }))

    function toggle() {
        open = !open
    }

    function run(index) {
        const action = actions[index]
        if (!action)
            return

        // close first, then hand the command to a detached process that outlives the shell
        open = false
        Quickshell.execDetached(action.command)
    }
}