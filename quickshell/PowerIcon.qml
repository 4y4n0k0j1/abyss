import QtQuick

StatusIcon {
    name: "session-shutdown"
    color: Theme.danger
    onClicked: AbyssPower.toggle()
}