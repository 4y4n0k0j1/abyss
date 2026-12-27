import QtQuick

Rectangle {
    id: root

    property bool active: false
    property bool showTrusted: false
    property int armed: 0

    visible: AbyssSettings.portWatcher
    implicitHeight: column.implicitHeight + 24
    radius: 18
    color: Theme.capsule

    Binding {
        target: AbyssPorts
        property: "watching"
        value: root.active
    }

    Timer {
        interval: 4000
        running: root.armed !== 0
        onTriggered: root.armed = 0
    }

    component Action: Text {
        id: action
        signal pressed()
        font.pixelSize: 12

        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            cursorShape: Qt.PointingHandCursor
            onClicked: action.pressed()
        }
    }

    Column {
        id: column
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 8

        Item {
            width: parent.width
            height: 16

            Text {
                text: AbyssPorts.fresh.length > 0 ? "Ports: " + AbyssPorts.fresh.length + " new" : "Ports: nothing new"
                color: AbyssPorts.fresh.length > 0 ? Theme.warning : Theme.muted
                font.pixelSize: 13
            }

            Action {
                anchors.right: parent.right
                text: root.showTrusted ? "Show new" : "Trusted (" + AbyssPorts.known.length + ")"
                color: Theme.muted
                onPressed: root.showTrusted = !root.showTrusted
            }
        }

        ListView {
            id: list
            width: parent.width
            height: Math.min(contentHeight, 118)
            clip: true
            spacing: 6
            boundsBehavior: Flickable.StopAtBounds
            model: root.showTrusted ? AbyssPorts.known : AbyssPorts.fresh

            delegate: Item {
                id: row
                required property var modelData
                width: list.width
                height: 34

                Column {
                    anchors.left: parent.left
                    anchors.right: buttons.left
                    anchors.rightMargin: 8

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: row.modelData.name + "  " + row.modelData.proto + " " + row.modelData.port
                        color: Theme.text
                        font.pixelSize: 12
                    }

                    Text {
                        text: row.modelData.exposed ? "Open to the network" : "This laptop only"
                        color: row.modelData.exposed ? Theme.danger : Theme.muted
                        font.pixelSize: 11
                    }
                }

                Row {
                    id: buttons
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 14

                    Action {
                        text: root.showTrusted ? "Forget" : "Trust"
                        color: Theme.accent
                        onPressed: AbyssPorts.setTrust(row.modelData.key, !root.showTrusted)
                    }

                    Action {
                        visible: row.modelData.mine
                        text: root.armed === row.modelData.pid ? "Confirm" : "Stop"
                        color: Theme.danger
                        onPressed: {
                            if (root.armed === row.modelData.pid) {
                                AbyssPorts.stop(row.modelData)
                                root.armed = 0
                            } else {
                                root.armed = row.modelData.pid
                            }
                        }
                    }
                }
            }
        }
    }
}
