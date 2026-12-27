import QtQuick

Rectangle {
    visible: AbyssPowerCut.active
    implicitHeight: 66
    radius: 18
    color: Theme.capsule

    Column {
        x: 12
        y: 12
        spacing: 6

        Text {
            text: "Power cut  ·  " + AbyssBattery.percent + "%"
            color: Theme.warning
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        BatteryForecast {
            id: forecast
            font.pixelSize: 13
        }
    }

    Timer {
        interval: 30000
        running: AbyssPowerCut.active
        repeat: true
        triggeredOnStart: true
        onTriggered: forecast.now = new Date()
    }
}
