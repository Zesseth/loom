import QtQuick
import qs.DCommon.Widgets
import Loom
import qs.DCommon.Common

// The signal path quality as an M3 assist chip: Roon's light (SignalDot, coloured by the path's
// quality) and its label ("Lossless", "Enhanced", ...). Click opens the stage chain; the
// tooltip is Roon's. `dotOnly` is the compact form (a 40 px tap target round the light).
Item {
    id: root
    property var sp: ({})
    property bool dotOnly: false
    signal clicked

    readonly property bool live: !!sp.clickable
    readonly property string tone: sp.tone || "off"
    readonly property string caption: sp.label || (tone === "off" ? "" : "Signal path")
    implicitWidth: chip.width
    implicitHeight: chip.height
    width: implicitWidth
    height: implicitHeight
    Accessible.role: Accessible.Button
    Accessible.name: "Signal path" + (sp.label ? ": " + sp.label : "")

    Rectangle {
        id: chip
        width: root.dotOnly ? 40 : Style.spacingS + 20 + (label.visible ? Style.spacingXS + label.implicitWidth : 0) + Style.spacingM
        height: root.dotOnly ? 40 : 32
        radius: height / 2
        color: "transparent"
        border.width: root.dotOnly ? 0 : 1
        border.color: root.live ? Style.outlineVariant : Style.withAlpha(Style.outlineVariant, 0.5)
        SignalDot {
            id: dot
            x: root.dotOnly ? (parent.width - width) / 2 : Style.spacingS
            anchors.verticalCenter: parent.verticalCenter
            tone: root.tone
            size: 20
        }
        LineText {
            id: label
            visible: !root.dotOnly && root.caption !== ""
            anchors.left: dot.right
            anchors.leftMargin: Style.spacingXS
            anchors.verticalCenter: parent.verticalCenter
            text: root.caption
            font.pixelSize: Style.fontSizeSmall
            font.weight: Style.fontWeightMedium
            color: root.live ? Style.onSurface : Style.onSurfaceVariant
        }
    }
    StateLayer {
        id: mouse
        disabled: !root.live
        cornerRadius: chip.radius
        anchors.fill: parent
        onClicked: if (root.live) root.clicked()
    }
    Loader {
        active: !!root.sp.tooltip && mouse.containsMouse && !mouse.pressed
        sourceComponent: Item { LoomTooltip { target: root; text: root.sp.tooltip } }
    }
}
