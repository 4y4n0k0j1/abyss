import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

ShellRoot {
    // lets a mango keybind drive the bar: qs -c abyss ipc call island toggle
    IpcHandler {
        target: "island"

        function toggle(): void {
            island.pinned = !island.pinned
        }

        function open(): void {
            island.pinned = true
        }

        function close(): void {
            island.pinned = false
        }
    }
    // power
        IpcHandler {
        target: "power"

        function toggle(): void {
            AbyssPower.toggle()
        }

        function open(): void {
            AbyssPower.open = true
        }

        function close(): void {
            AbyssPower.open = false
        }
    }

    PowerMenu {}

    OrbWindow {}
    NotePopup {}
    IpcHandler {
        target: "note"
        function toggle(): void { AbyssNote.open = !AbyssNote.open }
    }

    IpcHandler {
        target: "orb"
        function toggle(): void { AbyssOrb.toggle() }
        function open(): void { AbyssOrb.show() }
        function close(): void { AbyssOrb.close() }
        function fill(): void { AbyssOrb.toggleFill() }
    }


    PanelWindow {
        id: island

        property bool pinned: false

        // name of the open popup, empty when none is open
        property string popup: ""
        property real popupY: 0

        readonly property bool pointerNear: hoverTracker.hovered || soundPopup.hovered || clipboardPopup.hovered || networkPopup.hovered || bluetoothPopup.hovered || brightnessPopup.hovered || batteryPopup.hovered
        readonly property real popupX: Math.min(shape.x + shape.width + AbyssSettings.popupGap,
            AbyssSettings.edgeGap + basePillW * AbyssSettings.hoverScale + AbyssSettings.popupGap)

        // vertically centered on the icon that opened it, kept inside the screen
        function popupTop(h) {
            return Math.max(8, Math.min(island.height - h - 8, island.popupY - h / 2))
        }

        function togglePopup(name, anchor) {
            if (popup === name) {
                popup = ""
                return
            }
            const p = anchor.mapToItem(island.contentItem, anchor.width / 2, anchor.height / 2)
            popupY = p.y
            popup = name
        }

        onPinnedChanged: popup = ""

        property real expand: pinned ? 1.0 : 0.0
        Behavior on expand {
            NumberAnimation {
                duration: AbyssSettings.animationMs
                easing.type: Easing.InOutCubic
            }
        }

        property real hover: (hoverTracker.hovered && !pinned) ? 1.0 : 0.0
        Behavior on hover {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }

        readonly property real contentW: Math.max(pillClock.timeWidth, pillWeather.sampleWidth, pillIcons.implicitWidth)

        // never smaller than the content plus both fade zones, so nothing overflows the solid core
        readonly property real fadeSpace: 2 * (AbyssSettings.fadeWidth + AbyssSettings.contentPadding)
        readonly property real basePillW: Math.round(Math.max(AbyssSettings.pillWidth, contentW + fadeSpace))
        readonly property real basePillH: Math.round(Math.max(AbyssSettings.pillHeight, pillContent.implicitHeight + 2 * (AbyssSettings.fadeWidth + AbyssSettings.contentPadding + AbyssSettings.pillEndPadding)))

        // the setting is a minimum, wider content such as the two icon columns widens the strip
        readonly property real barContentW: Math.round(Math.max(AbyssSettings.barContentWidth, barContent.implicitWidth + 2 * AbyssSettings.contentPadding))

        // the content strip may fill at most the darker half of the bar
        readonly property real barW: Math.round(Math.max(basePillW * AbyssSettings.barWidthFactor, barContentW * 2))

        readonly property real growth: 1 + (AbyssSettings.hoverScale - 1) * hover
        readonly property real pillW: basePillW * growth
        readonly property real pillH: basePillH * growth

        // pill centre in screen coordinates, the orb leaves from here
        // the bindings read shape directly because they cannot see properties of the window
        Binding {
            target: AbyssOrb
            property: "originX"
            value: {
                shape.x; shape.width
                return shape.mapToItem(null, shape.width / 2, shape.height / 2).x
            }
        }
        Binding {
            target: AbyssOrb
            property: "originY"
            value: {
                shape.y; shape.height
                return shape.mapToItem(null, shape.width / 2, shape.height / 2).y
            }
        }
        Binding { target: AbyssOrb; property: "originSize"; value: shape.width }

        anchors {
            left: true
            top: true
            bottom: true
        }

        // the extra width is transparent room for popups, input is limited by the mask below
        implicitWidth: barW + AbyssSettings.popupGap + AbyssSettings.popupWidth
        color: "transparent"
        // 4 is mango's gappoh, which it adds after this zone
        exclusiveZone: (AbyssSettings.pushWindows && pinned) ? barW
            : Math.round(AbyssSettings.edgeGap + basePillW * AbyssSettings.hoverScale
                + AbyssSettings.popupGap) - 4
        WlrLayershell.namespace: "abyss-island"
        WlrLayershell.keyboardFocus: (AbyssNetwork.pending || AbyssPairing.prompt === "pin" || AbyssPairing.prompt === "passkey") ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        // only the visible shapes take mouse input, the rest of the window is click-through
        mask: Region {
            item: shape
            regions: [
                Region {
                    item: powerBack
                },
                Region {
                    item: soundPopup.opened ? soundPopup : null
                },
                Region {
                    item: clipboardPopup.opened ? clipboardPopup : null
                },
                Region {
                    item: networkPopup.opened ? networkPopup : null
                },
                Region {
                    item: bluetoothPopup.opened ? bluetoothPopup : null
                },
                Region {
                    item: brightnessPopup.opened ? brightnessPopup : null
                },
                Region {
                    item: batteryPopup.opened ? batteryPopup : null
                }
            ]
        }

        // closes a popup when the pointer has been away from the bar and the popups for a moment
        Timer {
            interval: 700
            running: island.popup !== "" && !island.pointerNear && !AbyssNetwork.pending && !AbyssPairing.busy
            onTriggered: island.popup = ""
        }

        Item {
            id: shape

            width: island.pillW + (island.barW - island.pillW) * island.expand
            height: island.pillH + (island.height - island.pillH) * island.expand
            x: AbyssSettings.edgeGap * (1 - island.expand)
            y: (island.height - height) / 2

            GradientPill {
                anchors.fill: parent
                fadeWidth: AbyssSettings.fadeWidth
                curve: (AbyssSettings.gradientCurve + (AbyssSettings.hoverCurve - AbyssSettings.gradientCurve) * island.hover) * (1 - island.expand) + AbyssSettings.barCurve * island.expand
                coreAlpha: AbyssSettings.coreOpacity
                edgeAlpha: AbyssSettings.edgeOpacity
                barMix: island.expand
            }

            // passive on purpose, so clicks still reach the clock and the icons
            HoverHandler {
                id: hoverTracker
            }

            ColumnLayout {
                id: pillContent
                anchors.centerIn: parent
                spacing: AbyssSettings.contentGap
                opacity: 1 - Math.min(1, island.expand * 3)
                visible: opacity > 0

                StatusIcon {
                    Layout.alignment: Qt.AlignHCenter
                    name: "abyss-mark"
                    size: AbyssSettings.pillIconPx
                    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/abyss-settings"])
                }

                ClockColumn {
                    id: pillClock
                    Layout.alignment: Qt.AlignHCenter
                    timePx: AbyssSettings.pillClockPx
                    showDate: false
                    onClicked: island.pinned = !island.pinned
                }

                WeatherReadout {
                    id: pillWeather
                    Layout.alignment: Qt.AlignHCenter
                    iconPx: AbyssSettings.pillIconPx
                    showTemp: false
                    showDetails: false
                }

                StatusIcons {
                    id: pillIcons
                    Layout.alignment: Qt.AlignHCenter
                    wide: false
                    iconPx: AbyssSettings.pillIconPx
                    onPopupRequested: function (name, anchor) {
                        island.togglePopup(name, anchor)
                    }
                }
            }

            ColumnLayout {
                id: barContent
                x: (island.barContentW - width) / 2
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: AbyssSettings.contentGap * 2
                anchors.bottomMargin: AbyssSettings.contentGap * 4 + AbyssSettings.barIconPx
                spacing: AbyssSettings.contentGap * 2
                opacity: Math.max(0, Math.min(1, (island.expand - 0.6) / 0.4))
                visible: opacity > 0

                ClockColumn {
                    Layout.alignment: Qt.AlignHCenter
                    timePx: AbyssSettings.barClockPx
                    showDate: true
                    onClicked: island.pinned = !island.pinned
                }

                WeatherReadout {
                    Layout.alignment: Qt.AlignHCenter
                    iconPx: AbyssSettings.barIconPx
                    showTemp: true
                    tempPx: AbyssSettings.barWeatherPx
                    showDetails: true
                    detailWidth: AbyssSettings.barContentWidth - 8
                }

                WorkspaceRow {
                    Layout.alignment: Qt.AlignHCenter
                    iconPx: AbyssSettings.barIconPx
                }

                StatusIcons {
                    Layout.alignment: Qt.AlignHCenter
                    wide: true
                    iconPx: AbyssSettings.barIconPx
                    onPopupRequested: function (name, anchor) {
                        island.togglePopup(name, anchor)
                    }
                }

                // takes all the spare height, so the power icon sits at the bottom edge
                Item {
                    Layout.fillHeight: true
                }
            }
        }

        Rectangle {
            id: powerBack
            width: AbyssSettings.pillIconPx + 16
            height: width
            radius: width / 2
            anchors.centerIn: barPower
            color: Qt.rgba(0, 0, 0, 0.55)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.08)
            opacity: 1 - Math.min(1, island.expand * 3)
            visible: opacity > 0

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: AbyssPower.toggle()
            }
        }

        PowerIcon {
            id: barPower
            size: Math.round(AbyssSettings.pillIconPx + (AbyssSettings.barIconPx - AbyssSettings.pillIconPx) * island.expand)
            x: Math.round((AbyssSettings.edgeGap + island.pillW / 2) * (1 - island.expand) + island.barContentW / 2 * island.expand - width / 2)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: AbyssSettings.contentGap * 2
        }

        ClipboardPopup {
            id: clipboardPopup
            opened: island.popup === "clipboard"
            x: island.popupX
            y: island.popupTop(height)
            onPicked: island.popup = ""
        }

        SoundPopup {
            id: soundPopup
            opened: island.popup === "sound"
            x: island.popupX
            y: island.popupTop(height)
        }

        NetworkPopup {
            id: networkPopup
            opened: island.popup === "network"
            x: island.popupX
            y: island.popupTop(height)
        }

        BluetoothPopup {
            id: bluetoothPopup
            opened: island.popup === "bluetooth"
            x: island.popupX
            y: island.popupTop(height)
        }

        BatteryPopup {
            id: batteryPopup
            opened: island.popup === "battery"
            x: island.popupX
            y: island.popupTop(height)
        }

        BrightnessPopup {
            id: brightnessPopup
            opened: island.popup === "brightness"
            x: island.popupX
            y: island.popupTop(height)
        }
    }

    NotificationToasts {}

    Dashboard {}

    IdleManager {}

    Wallpaper {}
    DesktopQuote {}
    PasteGuardToast {}
    PortToast {}
}
