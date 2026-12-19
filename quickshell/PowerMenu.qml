import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

PanelWindow {
    id: root

    // 0 to 1 and drives the fade, the window only exists while it is above 0
    property real shown: AbyssPower.open ? 1 : 0
    Behavior on shown {
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    // highlighted button, moved by the keyboard or the pointer
    property int current: AbyssPower.safeIndex

    // button waiting for its second click, -1 for none
    property int armed: -1

    // plain paths only: absolute, ~/ or relative to the shell, anything with a scheme is refused
    readonly property url imageUrl: {
        const p = AbyssSettings.powerMenuImage
        if (p === "" || p.indexOf("://") !== -1)
            return ""
        if (p.indexOf("~/") === 0)
            return "file://" + Quickshell.env("HOME") + p.slice(1)
        if (p.indexOf("/") === 0)
            return "file://" + p
        return Qt.resolvedUrl(p)
    }

    function activate(index) {
        const action = AbyssPower.actions[index]
        if (!action)
            return

        // risky actions need a second click or Enter within 3 seconds
        if (action.risky && AbyssSettings.powerMenuConfirm && armed !== index) {
            armed = index
            disarm.restart()
            return
        }
        AbyssPower.run(index)
    }

    visible: shown > 0
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "abyss-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: AbyssPower.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // start every opening from the safe button with nothing armed
    Connections {
        target: AbyssPower
        function onOpenChanged() {
            if (AbyssPower.open) {
                root.current = AbyssPower.safeIndex
                root.armed = -1
            }
        }
    }

    onCurrentChanged: {
        if (armed !== current)
            armed = -1
    }

    Timer {
        id: disarm
        interval: 3000
        onTriggered: root.armed = -1
    }

    Item {
        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: AbyssPower.open = false
        Keys.onLeftPressed: root.current = (root.current + AbyssPower.actions.length - 1) % AbyssPower.actions.length
        Keys.onRightPressed: root.current = (root.current + 1) % AbyssPower.actions.length
        Keys.onReturnPressed: root.activate(root.current)
        Keys.onEnterPressed: root.activate(root.current)
    }

    // dark backdrop, a click anywhere outside the card closes the menu
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.45 * root.shown

        MouseArea {
            anchors.fill: parent
            onClicked: AbyssPower.open = false
        }
    }

    Item {
        id: card

        // fits inside the chosen share of the screen and keeps the picture's own proportions
        readonly property real aspect: picture.implicitWidth > 0 && picture.implicitHeight > 0 ? picture.implicitWidth / picture.implicitHeight : 2.37
        readonly property real maxW: root.width * AbyssSettings.powerMenuScale
        readonly property real maxH: root.height * AbyssSettings.powerMenuScale
        readonly property real tile: Math.round(Math.max(72, Math.min(120, height * 0.2)))

        // extra picture around the card, so the blur has something to sample at the edges
        readonly property int bleed: 48

        // whole pixels only, a fractional size makes the edges blurry
        width: Math.round(Math.min(maxW, maxH * aspect))
        height: Math.round(width / aspect)
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
        opacity: root.shown
        scale: 0.96 + 0.04 * root.shown

        // shown when the picture is missing or still loading
        Rectangle {
            anchors.fill: parent
            radius: 24
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#16121a" }
                GradientStop { position: 1.0; color: "#2c1a1a" }
            }
        }

        // the picture and its blur, prepared off screen and larger than the card on every side
        Item {
            id: pictureLayer
            width: card.width + 2 * card.bleed
            height: card.height + 2 * card.bleed
            visible: false
            layer.enabled: true

            Image {
                id: picture
                anchors.fill: parent
                source: root.imageUrl
                sourceSize.width: 2560
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: false
            }

            MultiEffect {
                anchors.fill: picture
                source: picture
                blurEnabled: AbyssSettings.powerMenuBlur > 0
                blur: AbyssSettings.powerMenuBlur
                blurMax: 48
                autoPaddingEnabled: false
            }
        }

        // draws the picture, the flame vignette and the rounded cut in one pass, nothing can leave the card
        FlameCard {
            anchors.fill: parent
            source: pictureLayer
            margin: card.bleed
            cornerRadius: 24
            edgeWidth: AbyssSettings.powerMenuEdgeWidth
            flame: AbyssSettings.powerMenuFlame / 100
            animate: AbyssSettings.powerMenuAnimate
        }

        // swallows clicks on the card so they do not reach the backdrop
        MouseArea {
            anchors.fill: parent
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: card.height * 0.07
            width: row.implicitWidth + 40
            height: row.implicitHeight + 32
            radius: 28
            color: Qt.rgba(0, 0, 0, 0.45)
            border.width: 1
            border.color: Theme.capsule

            RowLayout {
                id: row
                anchors.centerIn: parent
                spacing: 18

                Repeater {
                    model: AbyssPower.actions

                    PowerButton {
                        required property var modelData
                        required property int index

                        size: card.tile
                        icon: modelData.icon
                        label: root.armed === index ? "Click again" : modelData.label
                        selected: root.current === index
                        armed: root.armed === index
                        onHovered: root.current = index
                        onActivated: root.activate(index)
                    }
                }
            }
        }
    }
}
