import QtQuick
import Loom

// The text under a section title or between settings rows.
LineText {
    width: parent ? parent.width : 0
    rightPadding: Ui.spacingS
    bottomPadding: Ui.spacingS
    color: Theme.onSurfaceVariant
    wrapMode: Text.WordWrap
    elide: Text.ElideNone
}
