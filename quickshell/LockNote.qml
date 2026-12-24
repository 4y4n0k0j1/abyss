import Quickshell
import Quickshell.Io
import QtQuick

Text {
    id: root

    property string note: ""

    width: 300
    visible: note !== ""
    text: note
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    horizontalAlignment: Text.AlignRight
    color: Theme.text
    font.pixelSize: 16

    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/abyss/note.txt"
        printErrors: false
        onLoaded: root.note = text().slice(0, 120)
    }
}
