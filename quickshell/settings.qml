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

        property int openCat: 0
        property string section: ""
        property string hovered: ""
        onOpenCatChanged: redraw.restart()
        onSectionChanged: {
            hovered = ""
            redraw.restart()
        }
        onHoveredChanged: wires.requestPaint()

        Timer {
            id: redraw
            interval: 60
            running: true
            onTriggered: wires.requestPaint()
        }
        property var edits: ({})
        property var defaults: ({})
        property string status: ""
        property bool leaving: false
        readonly property int changes: Object.keys(edits).length
        readonly property bool valid: subs.every(s => s.items.every(i => i.t !== "color" || AbyssSettings[i.k] === undefined || /^#[0-9a-fA-F]{6}$/.test(value(i.k))))

        readonly property var pages: [
            { name: "Appearance", subs: [
                { id: "theme", name: "Theme", items: [
                    { k: "accentColor", l: "Accent colour", t: "color" },
                    { k: "animationMs", l: "Animation (ms)", min: 100, max: 1500, step: 50 }
                ] },
                { id: "desktop", name: "Desktop", items: [
                    { k: "wallpaperPath", l: "Wallpaper", t: "image" },
                    { k: "wallpaperFill", l: "Wallpaper fit", t: "choice", options: ["cover", "contain", "stretch"] },
                    { k: "quoteShow", l: "Show the quote", t: "bool" },
                    { k: "quoteText", l: "Quote text", t: "text" },
                    { k: "quoteCorner", l: "Quote corner", t: "choice", options: ["top-left", "top-right", "bottom-left", "bottom-right"] },
                    { k: "quoteSize", l: "Quote size", min: 12, max: 120, step: 2 },
                    { k: "quoteColor", l: "Quote colour", t: "color" },
                    { k: "quoteShadow", l: "Quote shadow", t: "bool" },
                    { k: "quoteFont", l: "Quote font", t: "font" }
                ] },
                { id: "island", name: "Island", items: [
                    { k: "coreOpacity", l: "Pill centre darkness", min: 0.2, max: 1, step: 0.05 },
                    { k: "edgeOpacity", l: "Pill edge darkness", min: 0, max: 1, step: 0.05 },
                    { k: "gradientCurve", l: "Gradient curve", min: 0.5, max: 3, step: 0.1 },
                    { k: "hoverScale", l: "Hover growth", min: 1, max: 1.5, step: 0.05 },
                    { k: "capsuleOpacity", l: "Capsule opacity", min: 0, max: 0.3, step: 0.01 },
                    { k: "capsuleRadius", l: "Capsule roundness", min: 0, max: 30, step: 1 }
                ] },
                { id: "cube", name: "Cube", items: [
                    { k: "orbSizePercent", l: "Size (% of screen)", min: 20, max: 95, step: 5 },
                    { k: "orbGrowMs", l: "Open speed (ms)", min: 100, max: 3000, step: 100 },
                    { k: "orbMorph", l: "Liquid shape", min: 0, max: 3, step: 0.1 },
                    { k: "orbSpeed", l: "Motion speed", min: 1, max: 4, step: 1 },
                    { k: "orbBackdrop", l: "Backdrop dim", min: 0, max: 0.9, step: 0.05 },
                    { k: "orbAuraColor", l: "Aura colour", t: "color" },
                    { k: "orbRimColor", l: "Rim colour", t: "color" },
                    { k: "cubePathColor", l: "Circuit colour", t: "color" },
                    { k: "cubePathLength", l: "Circuit pulse length", min: 0, max: 3, step: 0.1 }
                ] },
                { id: "orbfill", name: "Cube full screen", items: [
                    { k: "orbFillQuality", l: "Render quality", min: 0.25, max: 1, step: 0.05 },
                    { k: "orbFillTint", l: "Surface colour", t: "color" },
                    { k: "orbFillEdge", l: "Front edge colour", t: "color" },
                    { k: "orbEyeLeftColor", l: "Left eye glow", t: "color" },
                    { k: "orbEyeRightColor", l: "Right eye glow", t: "color" }
                ] },
                { id: "powermenu", name: "Power menu", items: [
                    { k: "powerMenuImage", l: "Picture", t: "image" },
                    { k: "powerMenuScale", l: "Picture size", min: 0.3, max: 1, step: 0.05 },
                    { k: "powerMenuBlur", l: "Background blur", min: 0, max: 1, step: 0.05 },
                    { k: "powerMenuFlame", l: "Flame strength", min: 0, max: 100, step: 5 },
                    { k: "powerMenuEdgeWidth", l: "Flame edge width", min: 20, max: 240, step: 10 },
                    { k: "powerMenuAnimate", l: "Animate flames", t: "bool" }
                ] }
            ] },
            { name: "Layout", subs: [
                { id: "pill", name: "Pill", items: [
                    { k: "pillWidth", l: "Width", min: 30, max: 80, step: 1 },
                    { k: "pillHeight", l: "Height", min: 200, max: 500, step: 10 },
                    { k: "edgeGap", l: "Gap from screen edge", min: 0, max: 48, step: 1 },
                    { k: "pillEndPadding", l: "End padding", min: 0, max: 40, step: 1 },
                    { k: "pillIconPx", l: "Icon size", min: 14, max: 32, step: 1 },
                    { k: "pillClockPx", l: "Clock size", min: 12, max: 28, step: 1 }
                ] },
                { id: "bar", name: "Expanded bar", items: [
                    { k: "barWidthFactor", l: "Width", min: 1.5, max: 4, step: 0.1 },
                    { k: "contentGap", l: "Section spacing", min: 0, max: 30, step: 1 },
                    { k: "iconGap", l: "Icon spacing", min: 0, max: 24, step: 1 },
                    { k: "barIconPx", l: "Icon size", min: 18, max: 40, step: 1 },
                    { k: "barClockPx", l: "Clock size", min: 20, max: 48, step: 1 },
                    { k: "barWeatherPx", l: "Weather size", min: 18, max: 40, step: 1 },
                    { k: "pushWindows", l: "Bar pushes windows aside", t: "bool" }
                ] },
                { id: "popups", name: "Popups", items: [
                    { k: "popupWidth", l: "Width", min: 180, max: 360, step: 10 },
                    { k: "popupGap", l: "Gap from bar", min: 0, max: 24, step: 1 },
                    { k: "networkListRows", l: "Network list rows", min: 3, max: 10, step: 1 }
                ] }
            ] },
            { name: "Weather and location", subs: [
                { id: "location", name: "Location", items: [
                    { k: "locationQuery", l: "City", t: "text" },
                    { k: "ipFallback", l: "Guess by IP if the city fails", t: "bool" }
                ] },
                { id: "forecast", name: "Forecast", items: [
                    { k: "temperatureUnit", l: "Temperature unit", t: "choice", options: ["celsius", "fahrenheit"] },
                    { k: "weatherRefreshMinutes", l: "Refresh every (minutes)", min: 5, max: 60, step: 5 }
                ] }
            ] },
            { name: "Lock and security", subs: [
                { id: "lockscreen", name: "Lock screen", items: [
                    { k: "lockShowWeather", l: "Show weather", t: "bool" },
                    { k: "lockShowCity", l: "Show city name", t: "bool" },
                    { k: "lockShowMedia", l: "Show media controls", t: "bool" },
                    { k: "lockShowMediaTitles", l: "Show song titles", t: "bool" },
                    { k: "lockShowAway", l: "Show \"While you were away\"", t: "bool" }
                ] },
                { id: "idle", name: "Idle", items: [
                    { k: "idleScreenOffSeconds", l: "Screen off after (seconds)", min: 60, max: 1800, step: 30 },
                    { k: "idleLockSeconds", l: "Lock after (seconds)", min: 60, max: 3600, step: 30 }
                ] },
                { id: "intruder", name: "Intruder log", items: [] },
                { id: "ports", name: "Port watcher", items: [
                    { k: "portWatcher", l: "Watch open ports", t: "bool" },
                    { k: "portRefreshSeconds", l: "Scan while sidebar is open (seconds)", min: 2, max: 30, step: 1 },
                    { k: "portToast", l: "Toast for new network ports", t: "bool" },
                    { k: "portToastScanSeconds", l: "Scan while closed (seconds)", min: 5, max: 120, step: 5 },
                    { k: "portToastSeconds", l: "Toast stays for (seconds)", min: 5, max: 60, step: 1 }
                ] },
                { id: "usb", name: "USB sentry", items: [
                    { k: "usbSentry", l: "Watch for new USB devices", t: "bool" },
                    { k: "usbToastSeconds", l: "Toast stays for (seconds)", min: 5, max: 60, step: 1 }
                ] },
                { id: "pasteguard", name: "Paste guard", items: [
                    { k: "pasteGuard", l: "Warn about risky clipboard text", t: "bool" },
                    { k: "pasteGuardToastSeconds", l: "Warning stays for (seconds)", min: 5, max: 60, step: 1 }
                ] },
                { id: "power", name: "Power actions", items: [
                    { k: "powerMenuConfirm", l: "Confirm risky actions", t: "bool" }
                ] }
            ] },
            { name: "System", subs: [
                { id: "sound", name: "Sound and brightness", items: [
                    { k: "volumeStep", l: "Volume step (%)", min: 1, max: 10, step: 1 },
                    { k: "volumeMaxPercent", l: "Volume limit (%)", min: 50, max: 100, step: 5 },
                    { k: "brightnessStep", l: "Brightness step (%)", min: 1, max: 20, step: 1 },
                    { k: "brightnessMin", l: "Lowest brightness (%)", min: 1, max: 20, step: 1 }
                ] },
                { id: "battery", name: "Battery and power", items: [
                    { k: "batteryLowPercent", l: "Low battery (%)", min: 10, max: 40, step: 1 },
                    { k: "batteryCriticalPercent", l: "Critical battery (%)", min: 3, max: 20, step: 1 },
                    { k: "batteryPulse", l: "Pulse when low", t: "bool" },
                    { k: "batteryChargePulse", l: "Pulse when charging", t: "bool" },
                    { k: "powerAutoSwitch", l: "Switch power mode automatically", t: "bool" },
                    { k: "ecoAutoPercent", l: "Eco mode at (%)", min: 5, max: 50, step: 5 },
                    { k: "powerCut", l: "Power cut mode", t: "bool" },
                    { k: "powerCutEco", l: "Start eco mode in a power cut", t: "bool" }
                ] },
                { id: "network", name: "Network and data", items: [
                    { k: "dataDailyLimitMB", l: "Daily data limit (MB, 0 is off)", min: 0, max: 5000, step: 50 },
                    { k: "dataMonthlyLimitMB", l: "Monthly data limit (MB, 0 is off)", min: 0, max: 50000, step: 500 },
                    { k: "wifiWeakPercent", l: "Weak Wi-Fi below (%)", min: 10, max: 90, step: 5 }
                ] },
                { id: "workspaces", name: "Workspaces", items: [
                    { k: "workspaceCount", l: "Workspaces shown", min: 1, max: 9, step: 1 }
                ] }
            ] }
        ]

        readonly property var subs: pages.reduce((all, c) => all.concat(c.subs), [])
        readonly property var current: subs.find(s => s.id === section) || ({ items: [] })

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
                status = "Colours must look like #4da3ff"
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

        Component.onCompleted: {
            AbyssDashboard.open = true
            for (const s of subs)
                for (const i of s.items)
                    if (AbyssSettings[i.k] === undefined)
                        console.warn("settings menu: missing key " + i.k)
        }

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

        component ColorPicker: RowLayout {
            id: picker
            property string current: ""
            signal picked(string v)
            spacing: 8
            onCurrentChanged: if (hex.text !== current) hex.text = current

            Repeater {
                model: ["#000000", "#121212", "#1e1e1e", "#2e2e2e", "#ffffff", "#4da3ff", "#8a2be2", "#ff4d4d", "#ffb020", "#4cd964", "#00d1c1", "#ff5fa2"]

                Rectangle {
                    required property string modelData
                    implicitWidth: 28
                    implicitHeight: 28
                    radius: 14
                    color: modelData
                    border.width: picker.current.toLowerCase() === modelData ? 3 : 1
                    border.color: picker.current.toLowerCase() === modelData ? Theme.text : Theme.track

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: picker.picked(parent.modelData)
                    }
                }
            }

            Rectangle {
                implicitWidth: 100
                implicitHeight: 36
                radius: 10
                color: "black"

                TextInput {
                    id: hex
                    anchors.fill: parent
                    anchors.margins: 9
                    clip: true
                    maximumLength: 7
                    color: Theme.text
                    font.pixelSize: 14
                    Component.onCompleted: text = picker.current
                    onTextEdited: picker.picked(text)
                }
            }
        }

        component FontPicker: ColumnLayout {
            id: fonts
            property string current: ""
            signal picked(string v)
            readonly property var all: Qt.fontFamilies()
            spacing: 8

            Rectangle {
                implicitWidth: 320
                implicitHeight: 36
                radius: 10
                color: "black"

                TextInput {
                    id: search
                    anchors.fill: parent
                    anchors.margins: 9
                    clip: true
                    maximumLength: 60
                    color: Theme.text
                    font.pixelSize: 14

                    Text {
                        visible: search.text === ""
                        text: "Search fonts"
                        color: Theme.muted
                        font.pixelSize: 14
                    }
                }
            }

            ListView {
                implicitWidth: 320
                Layout.fillHeight: true
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: [""].concat(fonts.all.filter(f => f.toLowerCase().includes(search.text.toLowerCase())))

                delegate: Rectangle {
                    id: item
                    required property string modelData
                    width: ListView.view.width
                    height: 30
                    radius: 8
                    color: fonts.current === modelData ? Theme.accent : "transparent"

                    Text {
                        x: 10
                        width: parent.width - 20
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: item.modelData || "System default"
                        color: fonts.current === item.modelData ? "black" : Theme.text
                        font.family: item.modelData || Qt.application.font.family
                        font.pixelSize: 15
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: fonts.picked(item.modelData)
                    }
                }
            }
        }

        Canvas {
            id: wires
            anchors.fill: parent
            onWidthChanged: redraw.restart()
            onHeightChanged: redraw.restart()

            function side(item, right) {
                return item.mapToItem(wires, right ? item.width : 0, item.height / 2)
            }

            function link(ctx, a, b, on) {
                const c = Theme.accent
                const mid = (a.x + b.x) / 2
                ctx.strokeStyle = Qt.rgba(c.r, c.g, c.b, on ? 1 : 0.25)
                ctx.fillStyle = ctx.strokeStyle
                ctx.lineWidth = on ? 2 : 1
                ctx.beginPath()
                ctx.moveTo(a.x, a.y)
                ctx.bezierCurveTo(mid, a.y, mid, b.y, b.x, b.y)
                ctx.stroke()
                ctx.beginPath()
                ctx.arc(b.x, b.y, on ? 4 : 2.5, 0, 2 * Math.PI)
                ctx.fill()
            }

            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()
                const category = catRep.itemAt(win.openCat)
                if (!category)
                    return
                const from = side(category, true)

                let chosen = null
                for (let i = 0; i < subRep.count; i++) {
                    const sub = subRep.itemAt(i)
                    if (!sub)
                        continue
                    if (sub.modelData.id === win.section)
                        chosen = sub
                    else
                        link(ctx, from, side(sub, false), false)
                }
                if (!chosen)
                    return
                link(ctx, from, side(chosen, false), true)

                const start = side(chosen, true)
                const top = list.mapToItem(wires, 0, 0).y
                let lit = null
                for (let i = 0; i < list.count; i++) {
                    const row = list.itemAtIndex(i)
                    if (!row)
                        continue
                    const end = side(row, false)
                    if (end.y < top || end.y > top + list.height)
                        continue
                    if (row.key === win.hovered)
                        lit = end
                    else
                        link(ctx, start, end, false)
                }
                if (lit)
                    link(ctx, start, lit, true)
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 32
            spacing: 64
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
                    id: catRep
                    model: win.pages

                    Btn {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        label: modelData.name
                        on: win.openCat === index
                        onPressed: {
                            if (win.openCat !== index)
                                win.section = ""
                            win.openCat = index
                        }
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
                Layout.preferredWidth: 220
                Layout.fillWidth: false
                Layout.fillHeight: true
                Layout.topMargin: 48
                spacing: 10

                Repeater {
                    id: subRep
                    model: win.pages[win.openCat].subs

                    Btn {
                        required property var modelData
                        Layout.fillWidth: true
                        label: modelData.name
                        on: win.section === modelData.id
                        onPressed: win.section = modelData.id
                    }
                }

                Item { Layout.fillHeight: true }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 16

                ListView {
                    id: list
                    onContentYChanged: wires.requestPaint()
                    onCountChanged: redraw.restart()
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    boundsBehavior: Flickable.StopAtBounds
                    model: win.current.items.filter(i => AbyssSettings[i.k] !== undefined)

                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        readonly property string key: modelData.k
                        readonly property string type: modelData.t || "number"
                        width: ListView.view.width
                        height: type === "font" ? 300 : (type === "image" ? 124 : 54)
                        radius: 14
                        color: Theme.capsule

                        HoverHandler {
                            onHoveredChanged: if (hovered) win.hovered = row.key
                        }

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

                            Loader {
                                active: row.type === "color"
                                visible: active
                                sourceComponent: ColorPicker {
                                    current: win.value(row.key)
                                    onPicked: v => win.set(row.key, v)
                                }
                            }

                            Loader {
                                active: row.type === "font"
                                visible: active
                                Layout.fillHeight: true
                                Layout.topMargin: 10
                                Layout.bottomMargin: 10
                                sourceComponent: FontPicker {
                                    current: win.value(row.key)
                                    onPicked: v => win.set(row.key, v)
                                }
                            }

                            Loader {
                                active: row.type === "image"
                                visible: active
                                Layout.preferredWidth: 600
                                sourceComponent: PicturePicker {
                                    name: row.key
                                    current: win.value(row.key)
                                    fallback: win.defaults[row.key] || ""
                                    onPicked: path => win.set(row.key, path)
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
                    visible: win.section === "lockscreen"
                    Layout.fillWidth: true
                }

                IntruderSection {
                    visible: win.section === "intruder"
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
                            for (const item of win.current.items)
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
