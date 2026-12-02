import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property var modelData
    readonly property var net: modelData
    readonly property bool saved: net ? net.known : false
    readonly property bool active: net ? net.connected : false
    readonly property bool changing: net ? net.stateChanging : false
    readonly property bool expanded: AbyssNetwork.pending === net
    readonly property string joinKind: AbyssNetwork.joinKind(net)
    readonly property int headerHeight: 32

    property bool failed: false
    property bool joining: false
    property bool showPassword: false

    // the row grows to hold the join panel and shrinks back when it closes
    height: headerHeight + (expanded ? panel.implicitHeight + 8 : 0)
    clip: true

    Behavior on height {
        NumberAnimation {
            duration: 140
            easing.type: Easing.OutCubic
        }
    }

    component ActionButton: Rectangle {
        id: btn

        property string label
        property bool primary: false
        property bool usable: true
        signal clicked

        implicitWidth: lbl.implicitWidth + 22
        implicitHeight: 26
        radius: 8
        color: primary ? Theme.accent : Theme.capsule
        opacity: usable ? 1 : 0.4

        Text {
            id: lbl
            anchors.centerIn: parent
            text: btn.label
            color: btn.primary ? "#0b0b0b" : Theme.text
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }

        MouseArea {
            anchors.fill: parent
            enabled: btn.usable
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    function submit() {
        if (joinKind === "psk") {
            if (field.text.length < 8)
                return
            joining = true
            AbyssNetwork.joinWithPassword(net, field.text)
        } else if (joinKind === "open" || joinKind === "owe") {
            joining = true
            AbyssNetwork.joinOpen(net)
        } else {
            return
        }

        // wipe the box first, then close the panel
        field.text = ""
        showPassword = false
        AbyssNetwork.cancelJoin()
    }

    onExpandedChanged: {
        if (expanded) {
            // wait one tick so the panel is visible before it asks for focus
            if (joinKind === "psk")
                Qt.callLater(() => field.forceActiveFocus())
        } else {
            field.text = ""
            showPassword = false
        }
    }

    onActiveChanged: {
        if (active)
            joining = false
    }

    Connections {
        target: root.net
        ignoreUnknownSignals: true

        function onConnectionFailed() {
            root.failed = true
            failReset.restart()

            // a failed join reopens the panel so a typo does not mean starting over
            if (root.joining) {
                root.joining = false
                AbyssNetwork.beginJoin(root.net)
            }
        }
    }

    Timer {
        id: failReset
        interval: 4000
        onTriggered: root.failed = false
    }

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.headerHeight
        radius: 8
        color: (area.containsMouse && !root.active) ? Theme.capsule : "transparent"
    }

    // only the header is clickable, so the panel below keeps its own clicks
    MouseArea {
        id: area
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.headerHeight
        hoverEnabled: true
        cursorShape: root.active ? Qt.ArrowCursor : Qt.PointingHandCursor
        onClicked: {
            if (root.active)
                return
            if (root.saved)
                AbyssNetwork.connectNetwork(root.net)
            else
                AbyssNetwork.toggleJoin(root.net)
        }
    }

    RowLayout {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        height: root.headerHeight
        spacing: 8

        AbyssIcon {
            name: (root.net ? root.net.signalStrength : 0) * 100 >= AbyssSettings.wifiWeakPercent ? "wifi-full" : "wifi-weak"
            size: 16
            color: root.active ? Theme.wifiConnected : (root.saved ? Theme.text : Theme.muted)
        }

        Text {
            Layout.fillWidth: true
            text: root.net ? root.net.name : ""
            elide: Text.ElideRight
            color: root.active ? Theme.wifiConnected : (root.saved ? Theme.text : Theme.muted)
            font.pixelSize: 13
        }

        Glyph {
            visible: AbyssNetwork.needsPassword(root.net)
            kind: "lock"
            size: 12
            color: Theme.muted
        }

        Text {
            visible: root.failed || root.changing || (root.saved && !root.active)
            text: root.failed ? "Failed" : (root.changing ? "Connecting…" : "Saved")
            color: root.failed ? Theme.danger : Theme.muted
            font.pixelSize: 11
        }

        Glyph {
            visible: root.active
            kind: "check"
            size: 14
            color: Theme.wifiConnected
        }

        Item {
            visible: root.saved
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18

            Glyph {
                anchors.centerIn: parent
                kind: "close"
                size: 12
                color: forgetArea.containsMouse ? Theme.danger : Theme.muted
            }

            MouseArea {
                id: forgetArea
                anchors.fill: parent
                anchors.margins: -3
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: AbyssNetwork.forgetNetwork(root.net)
            }
        }
    }

    ColumnLayout {
        id: panel
        visible: root.expanded
        x: 8
        y: root.headerHeight + 2
        width: root.width - 16
        spacing: 6

        Text {
            visible: root.joinKind !== "psk"
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: Theme.muted
            font.pixelSize: 11
            text: root.joinKind === "open" ? "Open network, nothing protects your traffic" : (root.joinKind === "owe" ? "Open network, traffic is encrypted and no password is needed" : "This network type is not supported here, use your system network settings")
        }

        Rectangle {
            visible: root.joinKind === "psk"
            Layout.fillWidth: true
            Layout.preferredHeight: 30
            radius: 6
            color: Theme.track
            border.width: field.activeFocus ? 1 : 0
            border.color: Theme.accent

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 6

                TextInput {
                    id: field
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    clip: true
                    color: Theme.text
                    selectionColor: Theme.accent
                    font.pixelSize: 13
                    maximumLength: 64
                    echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase

                    Keys.onReturnPressed: root.submit()
                    Keys.onEnterPressed: root.submit()
                    Keys.onEscapePressed: AbyssNetwork.cancelJoin()

                    Text {
                        visible: field.text.length === 0
                        text: "Password"
                        color: Theme.muted
                        font.pixelSize: 13
                    }
                }

                Text {
                    text: root.showPassword ? "Hide" : "Show"
                    color: Theme.muted
                    font.pixelSize: 11

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.showPassword = !root.showPassword
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Item {
                Layout.fillWidth: true
            }

            ActionButton {
                label: "Cancel"
                onClicked: AbyssNetwork.cancelJoin()
            }

            ActionButton {
                visible: root.joinKind !== "unsupported"
                label: "Join"
                primary: true
                usable: root.joinKind !== "psk" || field.text.length >= 8
                onClicked: root.submit()
            }
        }
    }
}
