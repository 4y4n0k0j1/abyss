import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    anchors {
        bottom: true
        right: true
    }
    margins {
        bottom: 4
        right: 4
    }
    implicitWidth: 364
    implicitHeight: Math.max(1, column.implicitHeight + 24)
    visible: toasts.count > 0 || alerts.busy
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "abyss-notify"

    function iconSource(image, icon) {
        if (image)
            return image
        if (/^(file:\/\/|\/)/.test(icon))
            return icon
        return /^[A-Za-z0-9_.-]+$/.test(icon) ? Quickshell.iconPath(icon, true) : ""
    }

    function run(uid, id) {
        const entry = AbyssNotifications.history.find(h => h.uid === uid)
        if (!entry || !entry.live)
            return
        const action = entry.live.actions.find(a => a.identifier === id)
        if (action)
            action.invoke()
    }

    ListModel {
        id: toasts
    }

    Connections {
        target: AbyssNotifications
        function onArrived(item) {
            let count = 1
            for (let i = 0; i < toasts.count; i++) {
                const t = toasts.get(i)
                if (t.app === item.app && t.critical === item.critical) {
                    count = t.count + 1
                    toasts.remove(i)
                    break
                }
            }
            toasts.append({ uid: item.uid, count: count, app: item.app, summary: item.summary,
                body: item.body, icon: item.icon, image: item.image, critical: item.critical,
                timeout: item.timeout })
            if (toasts.count > 4)
                toasts.remove(0)
        }
    }

    Column {
        id: column
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 8

        AlertStack {
            id: alerts
            width: column.width
        }

        Repeater {
            model: toasts

            ToastCard {
                id: card

                required property int index
                required property string app
                required property string summary
                required property string body
                required property string icon
                required property string image
                required property bool critical
                required property int timeout
                required property int uid
                required property int count
                readonly property var entry: AbyssNotifications.history.find(h => h.uid === uid)
                readonly property var actions: entry ? entry.actions : []

                width: column.width
                urgent: critical
                clickable: true
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton)
                        root.run(card.uid, "default")
                    toasts.remove(card.index)
                }

                Timer {
                    interval: card.timeout > 0 ? Math.max(2000, Math.min(15000, card.timeout)) : 5000
                    running: !card.critical && !card.hovered
                    onTriggered: toasts.remove(card.index)
                }

                RowLayout {
                    id: row
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        Layout.alignment: Qt.AlignTop
                        radius: 10
                        color: Theme.capsule

                        Text {
                            anchors.centerIn: parent
                            visible: picture.status !== Image.Ready
                            text: card.app.charAt(0).toUpperCase()
                            color: Theme.text
                            font.pixelSize: 18
                        }

                        Image {
                            id: picture
                            anchors.fill: parent
                            anchors.margins: 4
                            source: root.iconSource(card.image, card.icon)
                            sourceSize: Qt.size(64, 64)
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            text: card.count > 1 ? card.app + "  ·  " + card.count : card.app
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: card.summary
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            visible: card.body !== ""
                            text: card.body
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.pixelSize: 12
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }
                        Flow {
                            Layout.fillWidth: true
                            Layout.topMargin: 4
                            spacing: 6

                            Repeater {
                                model: card.actions.filter(a => a.id !== "default")

                                Rectangle {
                                    id: button
                                    required property var modelData
                                    width: caption.implicitWidth + 20
                                    height: 26
                                    radius: 13
                                    color: area.containsMouse ? Theme.track : Theme.capsule

                                    Text {
                                        id: caption
                                        anchors.centerIn: parent
                                        text: button.modelData.text
                                        textFormat: Text.PlainText
                                        color: Theme.text
                                        font.pixelSize: 12
                                    }

                                    MouseArea {
                                        id: area
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            root.run(card.uid, button.modelData.id)
                                            toasts.remove(card.index)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
