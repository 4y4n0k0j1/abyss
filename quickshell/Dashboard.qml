import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    implicitWidth: 420
    implicitHeight: 820
    visible: AbyssDashboard.open
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "abyss-dashboard"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    readonly property var groups: {
        const byApp = new Map()
        for (const item of AbyssNotifications.history) {
            if (!byApp.has(item.app))
                byApp.set(item.app, [])
            byApp.get(item.app).push(item)
        }
        return Array.from(byApp, ([app, items]) => ({ app, items }))
    }

    component Label: Text {
        textFormat: Text.PlainText
        color: Theme.text
        font.pixelSize: 12
    }

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: Qt.rgba(0, 0, 0, 0.93)
        border.width: 1
        border.color: Theme.capsule
        focus: true
        Keys.onEscapePressed: AbyssDashboard.open = false

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            RowLayout {
                Label {
                    Layout.fillWidth: true
                    text: "Notifications"
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }
                Label {
                    text: AbyssNotifications.dnd ? "Do not disturb: on" : "Do not disturb: off"
                    color: AbyssNotifications.dnd ? Theme.accent : Theme.muted
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        cursorShape: Qt.PointingHandCursor
                        onClicked: AbyssNotifications.dnd = !AbyssNotifications.dnd
                    }
                }
                Label {
                    Layout.leftMargin: 16
                    text: "Clear"
                    color: Theme.danger
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        cursorShape: Qt.PointingHandCursor
                        onClicked: AbyssNotifications.clear()
                    }
                }
                Label {
                    Layout.leftMargin: 16
                    text: "✕"
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        cursorShape: Qt.PointingHandCursor
                        onClicked: AbyssDashboard.open = false
                    }
                }
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 14
                boundsBehavior: Flickable.StopAtBounds
                model: root.visible ? root.groups : []

                delegate: Column {
                    id: group
                    required property var modelData
                    width: ListView.view.width
                    spacing: 6

                    Label {
                        text: group.modelData.app + "  ·  " + group.modelData.items.length
                        color: Theme.muted
                    }

                    Repeater {
                        model: group.modelData.items

                        Rectangle {
                            id: entry
                            required property var modelData
                            width: group.width
                            height: lines.implicitHeight + 16
                            radius: 10
                            color: Theme.capsule

                            Column {
                                id: lines
                                x: 8
                                y: 8
                                width: parent.width - 16

                                Label {
                                    width: parent.width
                                    text: Qt.formatTime(new Date(entry.modelData.time), "HH:mm") + "  " + entry.modelData.summary
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                                Label {
                                    width: parent.width
                                    visible: text !== ""
                                    text: entry.modelData.body
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 3
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }

                Label {
                    anchors.centerIn: parent
                    visible: root.groups.length === 0
                    text: "Nothing yet"
                    color: Theme.muted
                }
            }

            IntruderSection {
                Layout.fillWidth: true
            }

            NoteEditor {
                Layout.fillWidth: true
            }

            LockWallpaperPicker {
                Layout.fillWidth: true
            }

            Label {
                Layout.fillWidth: true
                text: "Coming soon: profile, uptime, calendar, media, wallpapers, system"
                color: Theme.muted
                wrapMode: Text.Wrap
            }
        }
    }
}
