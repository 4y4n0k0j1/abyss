import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    implicitWidth: 440
    implicitHeight: 72
    visible: AbyssNote.open
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "abyss-note"
    WlrLayershell.keyboardFocus: AbyssNote.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    onVisibleChanged: if (visible) editor.focusInput()

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: Qt.rgba(0, 0, 0, 0.93)

        NoteEditor {
            id: editor
            anchors.fill: parent
            anchors.margins: 16
            onDone: AbyssNote.open = false
        }
    }
}
