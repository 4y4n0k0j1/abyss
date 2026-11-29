import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property var modelData
    readonly property var net: modelData
    readonly property bool saved: net.known
    readonly property bool active: net.connected
    property bool failed: false

    height: 32

    Connections {
        target: root.net
        ignoreUnknownSignals: true

        function onConnectionFailed() {
            root.failed = true
            failReset.restart()
        }
    }

    Timer {
        id: failReset
        interval: 4000
        onTriggered: root.failed = false
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: (area.containsMouse && root.saved && !root.active) ? Theme.capsule : "transparent"
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: (root.saved && !root.active) ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: AbyssNetwork.connectNetwork(root.net)
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 8

        AbyssIcon {
            name: root.net.signalStrength * 100 >= AbyssSettings.wifiWeakPercent ? "wifi-full" : "wifi-weak"
            size: 16
            color: root.active ? Theme.wifiConnected : (root.saved ? Theme.text : Theme.muted)
        }

        Text {
            Layout.fillWidth: true
            text: root.net.name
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
            visible: root.failed || root.net.stateChanging || (root.saved && !root.active)
            text: root.failed ? "Failed" : (root.net.stateChanging ? "Connecting…" : "Saved")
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
}
