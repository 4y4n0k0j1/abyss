import QtQuick
import QtQuick.Layouts

IconCapsule {
    id: root

    property real iconPx: 26

    visible: AbyssWorkspaces.shown.length > 0
    padding: AbyssSettings.capsulePadding

    GridLayout {
        columns: Math.max(1, Math.min(2, AbyssWorkspaces.shown.length))
        rowSpacing: AbyssSettings.iconGap
        columnSpacing: AbyssSettings.iconGap

        Repeater {
            model: AbyssWorkspaces.shown

            delegate: StatusIcon {
                required property var modelData

                Layout.alignment: Qt.AlignCenter
                name: "workspace"
                size: root.iconPx
                color: modelData.urgent ? Theme.danger : (modelData.active ? Theme.accent : Theme.text)
                onClicked: AbyssWorkspaces.switchTo(modelData.index)
            }
        }
    }
}
