import QtQuick
import Loom
import qs.DCommon.Common

// M3 state layer: hover/press tint over a control, in its shape. Per-corner radii are
// copied too (split buttons, connected groups, segmented rows set corners one by one;
// copying only `radius` left square tints poking out of their rounded corners).
Rectangle {
    id: root
    property color stateColor: Theme.onSurface
    property bool hovered: false
    property bool pressed: false
    property bool selected: false
    property bool focused: false

    anchors.fill: parent
    radius: parent.radius !== undefined ? parent.radius : 0
    // An unset corner on the parent reads back as its `radius`.
    topLeftRadius: parent.topLeftRadius !== undefined ? parent.topLeftRadius : radius
    topRightRadius: parent.topRightRadius !== undefined ? parent.topRightRadius : radius
    bottomLeftRadius: parent.bottomLeftRadius !== undefined ? parent.bottomLeftRadius : radius
    bottomRightRadius: parent.bottomRightRadius !== undefined ? parent.bottomRightRadius : radius
    color: stateColor
    opacity: pressed ? Style.stateLayerPressed : focused ? Style.stateLayerFocus : selected ? Style.stateLayerFocus : hovered ? Style.stateLayerHover : 0
    Behavior on opacity {
        NumberAnimation { duration: Style.expressiveDurations.expressiveEffects; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveEffects }
    }
}
