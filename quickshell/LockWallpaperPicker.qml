import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root

    property var files: []
    property var dirs: []
    property string current: ""
    property bool browsing: false
    readonly property bool active: AbyssDashboard.open
    readonly property string home: Quickshell.env("HOME")
    property string folder: home + "/Pictures"
    property string browse: folder
    readonly property string state: (Quickshell.env("XDG_STATE_HOME") || home + "/.local/state") + "/abyss/"

    function inHome(p) {
        return (p === home || p.startsWith(home + "/")) && !p.split("/").includes("..")
    }

    function choose(path) {
        current = path
        saved.setText(path)
    }

    function rescan() {
        files = []
        lister.running = true
    }

    function enter(path) {
        if (!inHome(path))
            return
        browse = path
        dirs = []
        dirLister.running = true
    }

    onActiveChanged: {
        if (!active)
            return
        browsing = false
        rescan()
    }

    FileView {
        id: saved
        path: root.state + "lock-wallpaper.txt"
        printErrors: false
        onLoaded: root.current = text().trim()
    }

    FileView {
        id: savedFolder
        path: root.state + "lock-wallpaper-folder.txt"
        printErrors: false
        onLoaded: {
            const p = text().trim()
            if (root.inHome(p)) {
                root.folder = p
                if (root.active)
                    root.rescan()
            }
        }
    }

    Process {
        id: lister
        command: ["find", root.folder, "-maxdepth", "2", "-type", "f",
            "(", "-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o", "-iname", "*.png", "-o", "-iname", "*.webp", ")"]
        stdout: StdioCollector {
            onStreamFinished: root.files = text.split("\n").filter(f => f !== "").sort().slice(0, 100)
        }
    }

    Process {
        id: dirLister
        command: ["find", root.browse, "-mindepth", "1", "-maxdepth", "1", "-type", "d", "!", "-name", ".*"]
        stdout: StdioCollector {
            onStreamFinished: root.dirs = text.split("\n").filter(d => d !== "").sort().slice(0, 100)
        }
    }

    component Action: Text {
        id: action
        signal pressed()
        color: Theme.accent
        font.pixelSize: 12

        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            cursorShape: Qt.PointingHandCursor
            onClicked: action.pressed()
        }
    }

    RowLayout {
        spacing: 16

        Text {
            Layout.fillWidth: true
            text: root.browsing ? "~" + root.browse.slice(root.home.length) : "Lock wallpaper"
            textFormat: Text.PlainText
            elide: Text.ElideLeft
            color: Theme.text
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Action {
            visible: root.browsing && root.browse !== root.home
            text: "Up"
            onPressed: root.enter(root.browse.slice(0, root.browse.lastIndexOf("/")))
        }

        Action {
            visible: root.browsing
            text: "Use this folder"
            onPressed: {
                root.folder = root.browse
                savedFolder.setText(root.folder)
                root.browsing = false
                root.rescan()
            }
        }

        Action {
            text: root.browsing ? "Cancel" : "Change folder"
            onPressed: {
                root.browsing = !root.browsing
                if (root.browsing)
                    root.enter(root.folder)
            }
        }
    }

    ListView {
        visible: !root.browsing
        Layout.fillWidth: true
        Layout.preferredHeight: 64
        orientation: ListView.Horizontal
        clip: true
        spacing: 8
        model: root.active && visible ? [""].concat(root.files) : []

        delegate: Rectangle {
            id: tile
            required property var modelData
            width: 100
            height: 64
            radius: 8
            color: Theme.capsule

            Image {
                anchors.fill: parent
                anchors.margins: 3
                source: tile.modelData === "" ? "" : "file://" + tile.modelData.split("/").map(encodeURIComponent).join("/")
                sourceSize.width: 200
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Text {
                anchors.centerIn: parent
                visible: tile.modelData === ""
                text: "Desktop"
                color: Theme.muted
                font.pixelSize: 12
            }

            Rectangle {
                anchors.fill: parent
                radius: 8
                color: "transparent"
                border.width: root.current === tile.modelData ? 2 : 0
                border.color: Theme.accent
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.choose(tile.modelData)
            }
        }
    }

    ListView {
        visible: root.browsing
        Layout.fillWidth: true
        Layout.preferredHeight: 64
        orientation: ListView.Horizontal
        clip: true
        spacing: 8
        model: visible ? root.dirs : []

        delegate: Rectangle {
            id: chip
            required property var modelData
            width: 110
            height: 64
            radius: 8
            color: Theme.capsule

            Text {
                anchors.fill: parent
                anchors.margins: 8
                text: chip.modelData.split("/").pop()
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                elide: Text.ElideRight
                maximumLineCount: 2
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                color: Theme.text
                font.pixelSize: 12
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.enter(chip.modelData)
            }
        }
    }
}
