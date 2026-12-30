import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    property bool entered: false
    readonly property bool shown: AbyssDashboard.open

    anchors.top: true
    anchors.bottom: true
    anchors.right: true
    implicitWidth: 920
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "abyss-sidebar"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region { item: root.shown ? panel : edge }
    onShownChanged: entered = false

    Item {
        id: edge
        anchors.right: parent.right
        width: 2
        height: parent.height

        HoverHandler { id: edgeHover }
    }

    Timer {
        interval: 300
        running: edgeHover.hovered && !root.shown
        onTriggered: AbyssDashboard.open = true
    }

    Timer {
        interval: 800
        running: root.shown && root.entered && !hover.hovered
        onTriggered: AbyssDashboard.open = false
    }

    Rectangle {
        id: panel
        width: parent.width
        height: parent.height
        x: root.shown ? 0 : width
        visible: x < width
        color: Qt.rgba(0, 0, 0, 0.93)
        focus: true
        Keys.onEscapePressed: AbyssDashboard.open = false

        Behavior on x {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }

        HoverHandler {
            id: hover
            onHoveredChanged: if (hovered) root.entered = true
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 16

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                spacing: 10
                PowerCutCard {
                    Layout.fillWidth: true
                }

                RowLayout {
                    spacing: 16

                    Text {
                        Layout.fillWidth: true
                        text: "Notifications"
                        color: Theme.text
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: AbyssNotifications.dnd ? "Do not disturb: on" : "Do not disturb: off"
                        color: AbyssNotifications.dnd ? Theme.accent : Theme.muted
                        font.pixelSize: 12
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -8
                            onClicked: AbyssNotifications.dnd = !AbyssNotifications.dnd
                        }
                    }

                    Text {
                        text: "Clear"
                        color: Theme.danger
                        font.pixelSize: 12
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -8
                            onClicked: AbyssNotifications.clear()
                        }
                    }
                }

                NotificationList {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: root.shown ? AbyssNotifications.history : []
                }

                NoteEditor {
                    Layout.fillWidth: true
                    onDone: AbyssDashboard.open = false
                }

                UsbCard {
                    Layout.fillWidth: true
                }

                LockMedia {
                    Layout.fillWidth: true
                    showTitles: true
                    visible: player !== null
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                spacing: 10

                CalendarCard {
                    id: calendar
                    Layout.fillWidth: true
                    Connections {
                        target: root
                        function onShownChanged() {
                            calendar.today = new Date()
                            calendar.shift = 0
                        }
                    }
                }

                StatsCard {
                    Layout.fillWidth: true
                    active: root.shown
                }

                DataCard {
                    Layout.fillWidth: true
                    active: root.shown
                }

                PortCard {
                    Layout.fillWidth: true
                    active: root.shown
                }



                Item { Layout.fillHeight: true }
            }
        }
    }
}
