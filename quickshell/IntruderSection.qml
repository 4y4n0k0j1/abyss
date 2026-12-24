import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root

    property var entries: []
    property bool armed: false
    readonly property bool active: AbyssDashboard.open
    readonly property string dir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/abyss/intruders"

    function refresh() {
        armed = false
        lister.running = true
    }

    function parse(out) {
        const found = new Map()
        for (const name of out.split("\n")) {
            const m = /^(\d{13})(\.jpg)?$/.exec(name)
            if (m)
                found.set(m[1], found.get(m[1]) === true || m[2] !== undefined)
        }
        entries = Array.from(found, ([stamp, photo]) => ({ stamp, photo }))
            .sort((a, b) => b.stamp - a.stamp)
    }

    onActiveChanged: if (active) refresh()
    Component.onCompleted: refresh()

    Process {
        id: lister
        command: ["find", root.dir, "-maxdepth", "1", "-type", "f", "-printf", "%f\n"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    RowLayout {
        Text {
            Layout.fillWidth: true
            text: "Failed unlocks · " + root.entries.length
            color: Theme.text
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Text {
            text: root.armed ? "Click again to clear" : "Clear"
            color: Theme.danger
            font.pixelSize: 12

            MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!root.armed) {
                        root.armed = true
                        return
                    }
                    Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/abyss-intruder", "clear"])
                    root.entries = []
                    root.armed = false
                }
            }
        }
    }

    ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: 100
        orientation: ListView.Horizontal
        clip: true
        spacing: 8
        model: root.active ? root.entries : []

        delegate: Rectangle {
            id: card
            required property var modelData
            readonly property string file: root.dir + "/" + modelData.stamp + ".jpg"
            width: 120
            height: 100
            radius: 10
            color: Theme.capsule

            Image {
                x: 4
                y: 4
                width: 112
                height: 72
                source: card.modelData.photo ? "file://" + card.file : ""
                sourceSize.width: 224
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 6
                text: Qt.formatDateTime(new Date(Number(card.modelData.stamp)), "d MMM HH:mm")
                color: Theme.muted
                font.pixelSize: 11
            }

            MouseArea {
                anchors.fill: parent
                enabled: card.modelData.photo
                onClicked: Quickshell.execDetached(["xdg-open", card.file])
            }
        }
    }
}
