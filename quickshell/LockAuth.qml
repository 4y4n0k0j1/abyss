import Quickshell
import Quickshell.Services.Pam
import QtQuick

Scope {
    id: root

    property string message: ""
    property string pending: ""
    property var failures: []
    readonly property bool busy: pam.active
    property int wrong: 0
    signal unlocked()

    function submit(password) {
        if (pam.active || password === "")
            return
        message = ""
        pending = password
        if (!pam.start()) {
            pending = ""
            message = "Could not start the password check"
        }
    }

    PamContext {
        id: pam
        configDirectory: "/usr/lib/pam.d"
        config: "swaylock"

        onPamMessage: {
            if (responseRequired) {
                respond(root.pending)
                root.pending = ""
            }
        }

        onCompleted: result => {
            root.pending = ""
            if (result === PamResult.Success) {
                root.unlocked()
            } else {
                root.failures = root.failures.concat([Date.now()]).slice(-20)
                root.wrong += 1
                const cmd = [Quickshell.env("HOME") + "/.local/bin/abyss-intruder", "record"]
                Quickshell.execDetached(root.wrong % 3 === 0 ? cmd.concat("photo") : cmd)
                root.message = "Wrong password"
            }
        }
    }
}
