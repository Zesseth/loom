import QtQuick
import qs.DCommon.Widgets
import Loom
import qs.DCommon.Common

// Navigation rail item (M3E). Expanded: horizontal, 56 high, full-width pill
// indicator, icon + label 8 apart. Collapsed: vertical, 56 x 32 pill indicator
// with the label (label medium) 4 below.
Item {
    id: root
    property string icon
    property string text
    property bool active: false
    property bool expanded: true
    property bool smart: false
    signal clicked

    width: parent ? parent.width : 220
    height: expanded ? 56 : 64
    Accessible.role: Accessible.PageTab
    Accessible.name: text
    Accessible.selected: active
    activeFocusOnTab: true
    Keys.onPressed: ev => { if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter || ev.key === Qt.Key_Space) { root.clicked(); ev.accepted = true; } }

    readonly property color fg: active ? Theme.onSecondaryContainer : Theme.onSurfaceVariant

    Rectangle {
        id: indicator
        x: root.expanded ? 0 : (root.width - width) / 2
        y: root.expanded ? 0 : 4
        width: root.expanded ? root.width : 56
        height: root.expanded ? 56 : 32
        radius: height / 2
        color: "transparent"
        // M3 active indicator: the newly active item's pill grows from its centre;
        // the previous one disappears at once (a cross-fade showed both selected).
        Rectangle {
            anchors.centerIn: parent
            height: parent.height
            radius: parent.radius
            width: parent.width * pill
            color: Theme.secondaryContainer
            visible: root.active
            property real pill: root.active ? 1 : 0.4
            Behavior on pill {
                enabled: root.active
                NumberAnimation { duration: Style.expressiveDurations.expressiveFastSpatial; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveFastSpatial }
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: Theme.onSecondaryContainer
            opacity: mouse.pressed ? Style.stateLayerPressed : root.activeFocus ? Style.stateLayerFocus : mouse.containsMouse ? Style.stateLayerHover : 0
            Behavior on opacity { NumberAnimation { duration: Style.expressiveDurations.expressiveEffects } }
        }
        DIcon {
            x: root.expanded ? 16 : (parent.width - width) / 2
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: Style.iconSize
            filled: root.active
            color: root.fg
        }
    }
    LineText {
        visible: root.expanded
        x: 16 + Style.iconSize + Style.spacingS
        width: root.width - x - Style.spacingL - (root.smart ? 20 : 0)
        anchors.verticalCenter: indicator.verticalCenter
        text: root.text
        font.pixelSize: Style.fontSizeMedium
        font.weight: Style.fontWeightMedium
        color: root.fg
    }
    DIcon {
        color: Theme.onSurfaceVariant
        visible: root.expanded && root.smart
        anchors.right: parent.right
        anchors.rightMargin: Style.spacingL
        anchors.verticalCenter: indicator.verticalCenter
        name: "auto_awesome"
        size: Style.iconSizeSmall
    }
    LineText {
        visible: !root.expanded
        anchors.top: indicator.bottom
        anchors.topMargin: 4
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.text
        font.pixelSize: Style.fontSizeSmall
        font.weight: root.active ? Style.fontWeightBold : Style.fontWeightMedium
        color: root.active ? Theme.secondary : Theme.onSurfaceVariant
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
