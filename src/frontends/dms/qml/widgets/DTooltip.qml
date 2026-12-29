import QtQuick
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

// M3 plain tooltip: inverse surface, body small, 24 high, 8 px side padding, corner XS.
// Shown after a short rest of the pointer, 4 px above its target (below it when the target
// is too close to the window top), centred on it and kept inside the window.
ToolTip {
    id: root
    property Item target
    parent: target
    delay: 600
    visible: Ui.tooltips
    margins: Style.spacingS
    padding: 0
    leftPadding: Style.spacingS
    rightPadding: Style.spacingS
    implicitHeight: Math.max(24, label.implicitHeight + Style.spacingXS * 2)
    implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
    x: target ? Math.round((target.width - width) / 2) : 0
    y: !target ? 0 : target.mapToItem(null, 0, 0).y - height - Style.spacingXS < Style.spacingS ? target.height + Style.spacingXS : -height - Style.spacingXS
    background: Rectangle { color: Theme.inverseSurface; radius: Style.cornerRadiusXS }
    // Roon's tooltip_with_keys: "Search (Ctrl+F)" shows the label and the keys as key caps.
    readonly property var parts: String(root.text).split("	")
    contentItem: Row {
        spacing: Style.spacingS
        LineText {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            text: root.parts[0]
            font.pixelSize: Style.fontSizeSmall
            color: Theme.inverseOnSurface
            elide: Text.ElideNone
        }
        Row {
            visible: root.parts.length > 1
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Repeater {
                model: root.parts.length > 1 ? root.parts[1].split("+") : []
                delegate: Rectangle {
                    required property string modelData
                    width: Math.max(18, cap.implicitWidth + 8)
                    height: 18
                    radius: Style.cornerRadiusXS
                    color: Theme.withAlpha(Theme.inverseOnSurface, 0.16)
                    LineText { id: cap; anchors.centerIn: parent; text: modelData; font.pixelSize: Style.fontSizeSmall - 1; color: Theme.inverseOnSurface; elide: Text.ElideNone }
                }
            }
        }
    }
    enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Style.expressiveDurations.expressiveFastEffects; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveFastEffects } }
    exit: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Style.expressiveDurations.expressiveFastEffects } }
}
