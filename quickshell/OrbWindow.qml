import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: root

    // 0 to 1, the orb growing from the pill to the middle of the screen
    property real grow: AbyssOrb.open ? 1 : 0
    Behavior on grow {
        NumberAnimation {
            duration: AbyssOrb.growMs
            easing.type: Easing.InOutCubic
        }
    }

    // 0 to 1, the dark spreading from the orb over the whole screen
    property real fillP: (AbyssOrb.open && AbyssOrb.fill && grow > 0.6) ? 1 : 0
    Behavior on fillP {
        NumberAnimation {
            duration: AbyssOrb.fillMs
            easing.type: Easing.InOutCubic
        }
    }

    // letters in flight, capped so fast typing cannot flood the scene
    property int flying: 0

    // whole words match at any length, word beginnings need three letters
    readonly property var matches: {
        const q = AbyssOrb.query.trim().toLowerCase()
        if (q === "")
            return []
        return AbyssOrb.results.filter(app => {
            const name = (app.name || "").toLowerCase()
            const words = name.split(/[\s\-_.]+/)
            return name === q || words.includes(q)
                || (q.length >= 3 && (name.startsWith(q) || words.some(word => word.startsWith(q))))
        })
    }

    // the window exists until both the orb and the dark have fully gone
    visible: grow > 0 || fillP > 0
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "abyss-orb"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: AbyssOrb.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // a small cube comes out of one side and swallows the letter
    function spawnLetter(ch) {
        if (flying >= 40)
            return
        const d = stage.diameter
        const cx = stage.width / 2
        const cy = stage.height / 2
        const side = Math.random() < 0.5 ? -1 : 1
        const portX = cx + side * d * 0.56
        const portY = cy + (Math.random() - 0.5) * d * 0.56
        const eater = letterComponent.createObject(stage, {
            text: ch,
            homeX: cx + side * d * 0.32,
            portX: portX,
            portY: portY,
            fromX: Math.max(30, Math.min(stage.width - 30, portX + side * d * (0.2 + Math.random() * 0.3))),
            fromY: cy + (Math.random() - 0.5) * d * 0.9,
            size: d * 0.075,
            z: 5
        })
        if (!eater)
            return
        flying++
        eater.landed.connect(() => bump.restart())
        eater.gone.connect(() => { flying-- })
    }

    function handleKey(event) {
        if (event.key === Qt.Key_Escape) {
            // first Esc clears what was typed, the next one closes the orb
            if (AbyssOrb.query !== "")
                AbyssOrb.query = ""
            else
                AbyssOrb.close()
            event.accepted = true
        } else if (event.key === Qt.Key_Tab) {
            AbyssOrb.fill = !AbyssOrb.fill
            event.accepted = true
        } else if (event.key === Qt.Key_Backspace) {
            AbyssOrb.query = AbyssOrb.query.slice(0, -1)
            event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            const best = (fillP > 0.5 ? AbyssOrb.results : matches)[0]
            if (best) {
                AbyssApps.launch(best)
                AbyssOrb.close()
            }
            event.accepted = true
        } else if (event.text.length === 1 && event.text >= " " && event.text !== "\u007f"
                   && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            if (AbyssOrb.query.length < 48) {
                AbyssOrb.query += event.text
                // letters only fly into the floating orb
                if (event.text !== " " && fillP < 0.5)
                    spawnLetter(event.text)
            }
            event.accepted = true
        }
    }

    Component {
        id: letterComponent
        SuckCube {}
    }

    Item {
        id: stage
        anchors.fill: parent
        focus: true
        Keys.onPressed: (event) => root.handleKey(event)

        // sphere diameter on screen
        readonly property real diameter: height * AbyssOrb.sizePercent / 100
        readonly property real startScale: Math.min(1, AbyssOrb.originSize / diameter)

        // smoothstep of grow, so the move eases in and out
        readonly property real moveP: root.grow * root.grow * (3 - 2 * root.grow)

        // 0 to 1 bump each time a letter is swallowed
        property real impact: 0

        HoverHandler { id: pointer }
        SequentialAnimation {
            id: bump
            NumberAnimation { target: stage; property: "impact"; to: 1; duration: 60 }
            NumberAnimation { target: stage; property: "impact"; to: 0; duration: 280; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: AbyssOrb.backdrop * root.grow
        }

        MouseArea {
            anchors.fill: parent
            onClicked: AbyssOrb.close()
        }

        // the dark that spreads from the orb in fill mode, it starts at the orb's own radius
        OrbFill {
            id: fillBg
            anchors.fill: parent
            reveal: root.fillP
            startR: (stage.diameter / 2) / Math.max(1, stage.height)
        }

        // in fill mode a click on the background must not close anything
        MouseArea {
            anchors.fill: parent
            enabled: root.fillP > 0.3
        }

        CubeBody {
            id: orb

            // the flat square is 80 percent of the old sphere diameter
            width: stage.diameter * 1.195
            height: width
            x: AbyssOrb.originX + (stage.width / 2 - AbyssOrb.originX) * stage.moveP - width / 2
            y: AbyssOrb.originY + (stage.height / 2 - AbyssOrb.originY) * stage.moveP - height / 2
            scale: (stage.startScale + (1 - stage.startScale) * root.grow) * (1 + 0.03 * stage.impact)
            opacity: Math.min(1, root.grow * 4) * (1 - Math.max(0, Math.min(1, (root.fillP - 0.1) / 0.45)))
            animate: root.visible && root.fillP < 0.6
            pointerX: (pointer.point.position.x - x) / width
            pointerY: (pointer.point.position.y - y) / height
            pointerOn: flat && pointer.hovered ? 1 : 0

            // flat while the pointer is on it or while something is typed
            flat: AbyssOrb.open && root.grow > 0.95 && (AbyssOrb.query !== ""
                || (pointer.hovered
                    && Math.abs(pointer.point.position.x - stage.width / 2) < stage.diameter * 0.45
                    && Math.abs(pointer.point.position.y - stage.height / 2) < stage.diameter * 0.45))
        }

        // the app matrix inside the orb, an icon only shows near the pointer or when it matches the search
        Item {
            id: matrix

            // layout numbers, these move into settings later
            readonly property int columns: 6
            readonly property real side: stage.diameter * 0.60
            readonly property real cell: side / columns
            readonly property real iconSize: cell * 0.62
            readonly property real spotRadius: cell * 2.2
            readonly property real hoverGrow: 1.35

            // most used apps normally, the best matches while something is typed
            readonly property var items: AbyssOrb.query === "" ? AbyssApps.top : root.matches.slice(0, columns * columns)

            width: side
            height: side
            anchors.centerIn: parent

            // appears once the orb has nearly finished growing and goes when the dark spreads
            opacity: Math.max(0, Math.min(1, (root.grow - 0.75) / 0.25)) * Math.max(0, 1 - root.fillP * 2.5) * orb.flatten
            enabled: AbyssOrb.open && root.fillP < 0.2 && orb.flatten > 0.9

            HoverHandler { id: hh }

            // the spotlight trails the pointer a little and fades in and out
            property real lightX: hh.point.position.x
            property real lightY: hh.point.position.y
            property real lightOn: hh.hovered ? 1 : 0
            Behavior on lightX { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
            Behavior on lightY { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
            Behavior on lightOn { NumberAnimation { duration: 200 } }

            // 1 while searching, every match is lit no matter where the pointer is
            property real lit: AbyssOrb.query !== "" ? 1 : 0
            Behavior on lit { NumberAnimation { duration: 180 } }

            // clicks on the orb body must not close it
            MouseArea { anchors.fill: parent }

            // always 36 slots, a slot without an app is hidden, so typing never rebuilds them
            Repeater {
                model: matrix.columns * matrix.columns

                delegate: Item {
                    id: cellItem
                    required property int index
                    readonly property var entry: matrix.items[index]
                    readonly property bool best: matrix.lit > 0.5 && index === 0

                    // 0 far from the spotlight and 1 at its centre, eased with smoothstep
                    readonly property real reveal: {
                        const dx = x + width / 2 - matrix.lightX
                        const dy = y + height / 2 - matrix.lightY
                        const r = Math.max(0, 1 - Math.hypot(dx, dy) / matrix.spotRadius)
                        return Math.max(matrix.lightOn * r * r * (3 - 2 * r), matrix.lit)
                    }
                    readonly property string iconSource: entry ? Quickshell.iconPath(entry.icon, true) : ""
                    property real grown: area.containsMouse ? matrix.hoverGrow : (best ? 1.2 : 1)
                    Behavior on grown { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                    visible: entry !== undefined
                    x: (index % matrix.columns) * matrix.cell
                        + (AbyssOrb.query === "" ? 0 : (matrix.columns - Math.min(matrix.items.length, matrix.columns)) * matrix.cell / 2)
                    y: Math.floor(index / matrix.columns) * matrix.cell
                        + (AbyssOrb.query === "" ? 0 : (matrix.columns - Math.ceil(matrix.items.length / matrix.columns)) * matrix.cell / 2)
                    width: matrix.cell
                    height: matrix.cell
                    opacity: reveal
                    scale: (0.6 + 0.4 * reveal) * grown

                    // ring around the app that Enter would launch
                    Rectangle {
                        anchors.centerIn: parent
                        width: matrix.iconSize * 1.4
                        height: width
                        radius: width / 2
                        color: "transparent"
                        border.width: 2
                        border.color: AbyssOrb.rimColor
                        opacity: cellItem.best ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }

                    Image {
                        anchors.centerIn: parent
                        width: matrix.iconSize
                        height: width
                        source: (root.visible && root.fillP < 0.5 && matrix.iconSize > 0) ? cellItem.iconSource : ""
                        sourceSize: Qt.size(width * 2, height * 2)
                        asynchronous: true
                        smooth: true
                        visible: cellItem.iconSource !== "" && status !== Image.Error
                    }

                    // apps without an icon show their first letter
                    Text {
                        anchors.centerIn: parent
                        visible: cellItem.iconSource === ""
                        text: cellItem.entry ? cellItem.entry.name.charAt(0).toUpperCase() : ""
                        color: Theme.text
                        font.pixelSize: matrix.iconSize * 0.6
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            AbyssApps.launch(cellItem.entry)
                            AbyssOrb.close()
                        }
                    }
                }
            }
        }

        // every app as a big icon with its name, shown in fill mode
        OrbGrid {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 56
            width: Math.min(stage.width * 0.86, 1180)
            height: stage.height - 56 - 48 - 28 - 32
            active: root.fillP > 0.6
            // the apps turn a little see-through while the eyes show, so the eyes read clearly
            opacity: Math.max(0, Math.min(1, (root.fillP - 0.6) / 0.4)) * (1 - 0.4 * fillBg.eyes)
            apps: AbyssOrb.query === "" ? AbyssApps.all : AbyssOrb.results
            onChosen: (entry) => {
                AbyssApps.launch(entry)
                AbyssOrb.close()
            }
        }

        // search bar, slides up from below the screen edge as the orb grows
        OrbSearchBar {
            width: Math.min(520, stage.width * 0.6)
            height: 48
            anchors.horizontalCenter: parent.horizontalCenter
            y: stage.height - 28 - height + (1 - root.grow) * (height + 40)
            opacity: root.grow
            text: AbyssOrb.query
            readonly property var list: root.fillP > 0.5 ? AbyssOrb.results : root.matches
            hint: AbyssOrb.query === "" ? "" : (list.length > 0 ? "Enter  " + list[0].name
                : (AbyssOrb.results.length > 0 ? "Keep typing" : "No match"))
        }
    }
}
