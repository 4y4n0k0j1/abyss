import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

ShellRoot {
    FloatingWindow {
        id: win
        title: "Abyss Settings"
        fullscreen: true
        implicitWidth: 1200
        implicitHeight: 800
        color: "#0b0b0f"
        onVisibleChanged: if (!visible) Qt.quit()

        property int page: 0
        property var edits: ({})
        property var defaults: ({})
        property string status: ""
        property bool leaving: false
        readonly property int changes: Object.keys(edits).length
        readonly property bool valid: /^#[0-9a-fA-F]{6}$/.test(value("accentColor"))

        readonly property var pages: [
            { name: "Appearance", items: [
                { k: "accentColor", l: "Accent colour (#rrggbb)", t: "text" },
                { k: "coreOpacity", l: "Pill centre darkness", min: 0.2, max: 1, step: 0.05 },
                { k: "edgeOpacity", l: "Pill edge darkness", min: 0, max: 1, step: 0.05 },
                { k: "gradientCurve", l: "Gradient curve", min: 0.5, max: 3, step: 0.1 },
                { k: "capsuleOpacity", l: "Capsule opacity", min: 0, max: 0.3, step: 0.01 },
                { k: "capsuleRadius", l: "Capsule roundness", min: 0, max: 30, step: 1 },
                { k: "hoverScale", l: "Hover growth", min: 1, max: 1.5, step: 0.05 },
                { k: "animationMs", l: "Animation (ms)", min: 100, max: 1500, step: 50 },
                { k: "wallpaperPath", l: "Desktop wallpaper path", t: "text" },
                { k: "wallpaperFill", l: "Wallpaper fit", t: "choice", options: ["cover", "contain", "stretch"] }
            ] },
            { name: "Bar and layout", items: [
                { k: "pillWidth", l: "Pill width", min: 30, max: 80, step: 1 },
                { k: "pillHeight", l: "Pill height", min: 200, max: 500, step: 10 },
                { k: "edgeGap", l: "Gap from screen edge", min: 0, max: 48, step: 1 },
                { k: "barWidthFactor", l: "Expanded bar width", min: 1.5, max: 4, step: 0.1 },
                { k: "contentGap", l: "Section spacing", min: 0, max: 30, step: 1 },
                { k: "iconGap", l: "Icon spacing", min: 0, max: 24, step: 1 },
                { k: "pillIconPx", l: "Pill icon size", min: 14, max: 32, step: 1 },
                { k: "barIconPx", l: "Bar icon size", min: 18, max: 40, step: 1 },
                { k: "pillClockPx", l: "Pill clock size", min: 12, max: 28, step: 1 },
                { k: "barClockPx", l: "Bar clock size", min: 20, max: 48, step: 1 },
                { k: "popupWidth", l: "Popup width", min: 180, max: 360, step: 10 },
                { k: "workspaceCount", l: "Workspaces shown", min: 1, max: 9, step: 1 },
                { k: "pushWindows", l: "Bar pushes windows aside", t: "bool" }
            ] },
            { name: "Weather and location", items: [
                { k: "locationQuery", l: "City", t: "text" },
                { k: "ipFallback", l: "Guess by IP if the city fails", t: "bool" },
                { k: "temperatureUnit", l: "Temperature unit", t: "choice", options: ["celsius", "fahrenheit"] },
                { k: "weatherRefreshMinutes", l: "Refresh every (minutes)", min: 5, max: 60, step: 5 },
                { k: "barWeatherPx", l: "Bar weather size", min: 18, max: 40, step: 1 }
            ] },
            { name: "Lock screen", items: [
                { k: "lockShowWeather", l: "Show weather", t: "bool" },
                { k: "lockShowCity", l: "Show city name", t: "bool" },
                { k: "lockShowMedia", l: "Show media controls", t: "bool" },
                { k: "lockShowMediaTitles", l: "Show song titles", t: "bool" },
                { k: "lockShowAway", l: "Show \"While you were away\"", t: "bool" },
                { k: "idleScreenOffSeconds", l: "Screen off after (seconds)", min: 60, max: 1800, step: 30 },
                { k: "idleLockSeconds", l: "Lock after (seconds)", min: 60, max: 3600, step: 30 }
            ] }
        ]

        function value(key) {
            return edits[key] !== undefined ? edits[key] : AbyssSettings[key]
        }

        function set(key, v) {
            const next = Object.assign({}, edits)
            if (v === AbyssSettings[key])
                delete next[key]
            else
                next[key] = v
            edits = next
            status = ""
            leaving = false
        }

        function save() {
            if (!valid) {
                status = "Accent colour must look like #4da3ff"
                return
            }
            let data = {}
            const raw = live.text().trim()
            if (raw !== "") {
                try {
                    data = JSON.parse(raw)
                } catch (e) {
                    status = "settings.json is broken, nothing saved"
                    return
                }
            }
            Object.assign(data, edits)
            live.setText(JSON.stringify(data, null, 4) + "\n")
            edits = {}
            status = "Saved"
        }

        function close() {
            if (changes > 0 && !leaving) {
                leaving = true
                status = "Unsaved changes, press Close again to discard"
                return
            }
            Qt.quit()
        }

        Component.onCompleted: AbyssDashboard.open = true

        FileView {
            id: live
            path: Quickshell.env("HOME") + "/.config/abyss/settings.json"
            blockLoading: true
            watchChanges: true
            printErrors: false
            onFileChanged: reload()
        }

        FileView {
            path: Quickshell.env("HOME") + "/abyss/defaults/settings.json"
            onLoaded: win.defaults = JSON.parse(text())
        }

        component Btn: Rectangle {
            id: btn
            property string label: ""
            property bool on: false
            signal pressed()
            implicitWidth: caption.implicitWidth + 32
            implicitHeight: 38
            radius: 12
            color: on ? Theme.accent : Theme.capsule
            opacity: enabled ? 1 : 0.4

            Text {
                id: caption
                anchors.centerIn: parent
                text: btn.label
                color: btn.on ? "black" : Theme.text
                font.pixelSize: 14
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: btn.pressed()
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 32
            spacing: 32
            focus: true
            Keys.onEscapePressed: win.close()

            ColumnLayout {
                Layout.preferredWidth: 230
                Layout.fillWidth: false
                Layout.fillHeight: true
                spacing: 10

                Text {
                    text: "Settings"
                    color: Theme.text
                    font.pixelSize: 28
                    font.weight: Font.DemiBold
                }

                Repeater {
                    model: win.pages

                    Btn {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        label: modelData.name
                        on: win.page === index
                        onPressed: win.page = index
                    }
                }

                Item { Layout.fillHeight: true }

                Btn {
                    Layout.fillWidth: true
                    label: "Close"
                    onPressed: win.close()
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 16

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    boundsBehavior: Flickable.StopAtBounds
                    model: win.pages[win.page].items

                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        readonly property string key: modelData.k
                        readonly property string type: modelData.t || "number"
                        width: ListView.view.width
                        height: 54
                        radius: 14
                        color: Theme.capsule

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 18
                            anchors.rightMargin: 18
                            spacing: 14

                            Text {
                                Layout.fillWidth: true
                                text: row.modelData.l
                                color: win.edits[row.key] !== undefined ? Theme.accent : Theme.text
                                font.pixelSize: 15
                            }

                            Btn {
                                visible: row.type === "bool"
                                label: win.value(row.key) ? "On" : "Off"
                                on: !!win.value(row.key)
                                onPressed: win.set(row.key, !win.value(row.key))
                            }

                            Repeater {
                                model: row.type === "choice" ? row.modelData.options : []

                                Btn {
                                    required property string modelData
                                    label: modelData
                                    on: win.value(row.key) === modelData
                                    onPressed: win.set(row.key, modelData)
                                }
                            }

                            Rectangle {
                                visible: row.type === "text"
                                implicitWidth: 320
                                implicitHeight: 36
                                radius: 10
                                color: "black"

                                TextInput {
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    clip: true
                                    maximumLength: 200
                                    color: Theme.text
                                    font.pixelSize: 14
                                    text: row.type === "text" ? win.value(row.key) : ""
                                    onTextEdited: win.set(row.key, text)
                                }
                            }

                            Rectangle {
                                id: track
                                visible: row.type === "number"
                                implicitWidth: 260
                                implicitHeight: 6
                                radius: 3
                                color: Theme.track
                                readonly property real ratio: row.type === "number" ? Math.max(0, Math.min(1, (win.value(row.key) - row.modelData.min) / (row.modelData.max - row.modelData.min))) : 0

                                Rectangle {
                                    width: parent.width * track.ratio
                                    height: parent.height
                                    radius: 3
                                    color: Theme.accent
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -12
                                    preventStealing: true
                                    function pick(x) {
                                        const m = row.modelData
                                        const r = Math.max(0, Math.min(1, (x - 12) / track.width))
                                        const v = m.min + Math.round(r * (m.max - m.min) / m.step) * m.step
                                        win.set(row.key, Number(v.toFixed(2)))
                                    }
                                    onPressed: mouse => pick(mouse.x)
                                    onPositionChanged: mouse => pick(mouse.x)
                                }
                            }

                            Text {
                                visible: row.type === "number"
                                Layout.preferredWidth: 44
                                horizontalAlignment: Text.AlignRight
                                text: row.type === "number" ? Number(Number(win.value(row.key)).toFixed(2)) : ""
                                color: Theme.muted
                                font.pixelSize: 14
                            }
                        }
                    }
                }

                LockWallpaperPicker {
                    visible: win.page === 3
                    Layout.fillWidth: true
                }

                IntruderSection {
                    visible: win.page === 3
                    Layout.fillWidth: true
                }

                RowLayout {
                    spacing: 12

                    Text {
                        Layout.fillWidth: true
                        text: win.status
                        color: Theme.muted
                        font.pixelSize: 14
                    }

                    Btn {
                        label: "Reset page"
                        onPressed: {
                            for (const item of win.pages[win.page].items)
                                if (win.defaults[item.k] !== undefined)
                                    win.set(item.k, win.defaults[item.k])
                        }
                    }

                    Btn {
                        label: win.changes > 0 ? "Save (" + win.changes + ")" : "Save"
                        on: win.changes > 0
                        enabled: win.changes > 0
                        onPressed: win.save()
                    }
                }
            }
        }
    }
}
