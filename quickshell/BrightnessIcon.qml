import QtQuick

StatusIcon {
    visible: AbyssBrightness.available
    name: "brightness"

    onWheeled: function (steps) {
        AbyssBrightness.nudge(steps * AbyssBrightness.step)
    }
}
