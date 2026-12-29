import QtQuick
import Loom
import qs.DCommon.Common

// Roon's "E" mark for explicit content.
Rectangle {
    implicitWidth: 16
    implicitHeight: 16
    radius: Style.cornerRadiusXS
    color: Theme.surfaceContainerHighest
    LineText {
        anchors.centerIn: parent
        text: "E"
        font.pixelSize: 10
        font.weight: Style.fontWeightBold
        color: Theme.onSurfaceVariant
    }
}
