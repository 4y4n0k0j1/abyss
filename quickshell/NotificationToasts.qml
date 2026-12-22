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
        bottom: 16
        right: 16
    }
    implicitWidth: 340
    implicitHeight: Math.max(1, column.implicitHeight)
    visible: toasts.count > 0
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

    ListModel {
        id: toasts
    }

    Connections {
        target: AbyssNotifications
        function onArrived(item) {
            toasts.append({ app: item.app, summary: item.summary, body: item.body, icon: item.icon,
                image: item.image, critical: item.critical, timeout: item.timeout })
            if (toasts.count > 4)
                toasts.remove(0)
        }
    }

    Column {
        id: column
        width: parent.width
        spacing: 8

        Repeater {
            model: toasts

            Rectangle {
                id: card

                required property int index
                required property string app
                required property string summary
                required property string body
                required property string icon
                required property string image
                required property bool critical
                required property int timeout

                width: column.width
                height: row.implicitHeight + 24
                radius: 16
                color: Qt.rgba(0, 0, 0, 0.9)
                border.width: 1
                border.color: critical ? Theme.danger : Theme.capsule

                NumberAnimation on x {
                    from: 60
                    to: 0
                    duration: 180
                    easing.type: Easing.OutCubic
                }

                HoverHandler {
                    id: hover
                }

                Timer {
                    interval: card.timeout > 0 ? Math.max(2000, Math.min(15000, card.timeout)) : 5000
                    running: !card.critical && !hover.hovered
                    onTriggered: toasts.remove(card.index)
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: toasts.remove(card.index)
                }

                RowLayout {
                    id: row
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 12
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
                            text: card.app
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
                    }
                }
            }
        }
    }
}
