import QtQuick

Rectangle {
    id: root

    property date today: new Date()
    property int shift: 0
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + shift, 1)
    readonly property int offset: (month.getDay() + 6) % 7

    implicitHeight: grid.height + 56
    radius: 18
    color: Theme.capsule

    component Arrow: Text {
        id: arrow
        signal pressed()
        color: Theme.accent
        font.pixelSize: 18
        MouseArea {
            anchors.fill: parent
            anchors.margins: -10
            cursorShape: Qt.PointingHandCursor
            onClicked: arrow.pressed()
        }
    }

    Arrow { x: 18; y: 8; text: "‹"; onPressed: root.shift-- }
    Arrow { x: parent.width - width - 18; y: 8; text: "›"; onPressed: root.shift++ }

    Text {
        y: 12
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDate(root.month, "MMMM yyyy")
        color: Theme.text
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }

    Grid {
        id: grid
        y: 44
        anchors.horizontalCenter: parent.horizontalCenter
        columns: 7

        Repeater {
            model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
            Text {
                required property string modelData
                width: 48
                height: 22
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: Theme.muted
                font.pixelSize: 11
            }
        }

        Repeater {
            model: 42
            Rectangle {
                id: day
                required property int index
                readonly property date date: new Date(root.month.getFullYear(), root.month.getMonth(), 1 - root.offset + index)
                readonly property bool isToday: date.toDateString() === root.today.toDateString()
                width: 48
                height: 24
                radius: 12
                color: isToday ? Theme.accent : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: day.date.getDate()
                    color: day.isToday ? "black" : (day.date.getMonth() === root.month.getMonth() ? Theme.text : Theme.muted)
                    opacity: day.date.getMonth() === root.month.getMonth() ? 1 : 0.4
                    font.pixelSize: 12
                }
            }
        }
    }
}
