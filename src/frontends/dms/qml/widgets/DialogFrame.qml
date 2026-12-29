import QtQuick
import QtQuick.Controls.Basic
import qs.DCommon.Common
import Loom

// A dialog with a layout of its own: the middle of the window, as wide as dialogWidth where there is room.
LoomPopup {
    property real dialogWidth: 440
    dialog: true
    parent: Overlay.overlay
    anchors.centerIn: Overlay.overlay
    width: Math.min(dialogWidth, parent ? parent.width - Style.spacingXL * 2 : dialogWidth)
    padding: Style.spacingL
}
