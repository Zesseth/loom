import QtQuick
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

// Roon's preset menus (menu_dsp_engine, menu_parametric_equalizer) in the DMenu look: optional rows on
// top (Save, Revert), one row per preset (tap loads it, the ⋮ edits it), and the footer row
// ("Save preset as...", "Save EQ as..."). Compact windows get a bottom sheet like DMenu.
Popup {
    id: root
    property var presets: []          // [{oid, name}]
    property string activeOid: ""
    property var topItems: []         // [{text, action}]
    property string footerText: "Save preset as..."
    property string emptyText: "You don't have any presets"
    signal topTriggered(string action)
    signal load(string oid)
    signal edit(string oid, string name)
    signal saveAs

    readonly property bool sheet: Ui.compact && !!Overlay.overlay
    function placeSheet() {
        if (!sheet || !parent) return;
        const o = parent.mapFromItem(Overlay.overlay, 0, Overlay.overlay.height - height);
        x = parent.mapFromItem(Overlay.overlay, 0, 0).x;
        y = o.y;
    }
    modal: sheet
    dim: sheet
    Overlay.modal: Rectangle { color: Theme.withAlpha(Theme.scrim, 0.32) }
    onAboutToShow: Qt.callLater(placeSheet)
    onHeightChanged: if (visible) placeSheet()
    padding: Style.spacingXS
    margins: sheet ? 0 : Style.spacingS   // the phone sheet is full width: window margins pushed it past the edge
    focus: true
    width: sheet ? Overlay.overlay.width : 300
    background: Rectangle {
        color: Theme.surfaceContainerLow
        radius: Style.cornerRadiusL
        border.width: 1
        border.color: Theme.withAlpha(Theme.outlineVariant, 0.5)
    }
    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Style.expressiveDurations.expressiveFastEffects; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveFastEffects }
        NumberAnimation { property: "scale"; from: 0.92; to: 1; duration: Style.expressiveDurations.expressiveFastSpatial; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveFastSpatial }
    }
    exit: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Style.expressiveDurations.expressiveFastEffects } }

    component MenuRow: Rectangle {
        id: mr
        property string label
        property bool checked: false
        property bool accent: false
        property bool hasMore: false
        signal picked
        signal more
        width: col.width
        height: 44
        radius: checked ? height / 2 : Style.cornerRadiusXS
        color: checked ? Theme.tertiaryContainer : "transparent"
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: Theme.onSurface
            opacity: rowMouse.pressed ? Style.stateLayerPressed : rowMouse.containsMouse ? Style.stateLayerHover : 0
        }
        MouseArea { id: rowMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mr.picked() }
        LineText {
            anchors.left: parent.left
            anchors.leftMargin: Style.spacingM
            anchors.right: moreBtn.visible ? moreBtn.left : parent.right
            anchors.rightMargin: Style.spacingS
            anchors.verticalCenter: parent.verticalCenter
            text: mr.label
            font.weight: mr.checked || mr.accent ? Style.fontWeightMedium : Theme.fontWeight
            color: mr.checked ? Theme.onTertiaryContainer : mr.accent ? Theme.primary : Theme.onSurface
        }
        LoomIconButton {
            id: moreBtn
            visible: mr.hasMore
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            buttonSize: 36
            iconName: "more_vert"
            tooltipText: "Edit"
            onClicked: mr.more()
        }
    }

    contentItem: Column {
        id: col
        spacing: 2
        Repeater {
            model: root.topItems
            delegate: MenuRow {
                required property var modelData
                label: modelData.text
                onPicked: { root.close(); root.topTriggered(modelData.action); }
            }
        }
        Rectangle { visible: root.topItems.length > 0; width: col.width; height: 9; color: "transparent"; Rectangle { anchors.centerIn: parent; width: parent.width - Style.spacingS * 2; height: 1; color: Theme.outlineVariant } }
        LineText {
            visible: root.presets.length === 0
            width: col.width
            leftPadding: Style.spacingM
            topPadding: Style.spacingS
            bottomPadding: Style.spacingS
            text: root.emptyText
            color: Theme.onSurfaceVariant
        }
        Repeater {
            model: root.presets
            delegate: MenuRow {
                required property var modelData
                label: modelData.name
                checked: modelData.oid === root.activeOid
                hasMore: true
                onPicked: { root.close(); root.load(modelData.oid); }
                onMore: { root.close(); root.edit(modelData.oid, modelData.name); }
            }
        }
        Rectangle { width: col.width; height: 9; color: "transparent"; Rectangle { anchors.centerIn: parent; width: parent.width - Style.spacingS * 2; height: 1; color: Theme.outlineVariant } }
        MenuRow {
            label: root.footerText
            accent: true
            onPicked: { root.close(); root.saveAs(); }
        }
    }
}
