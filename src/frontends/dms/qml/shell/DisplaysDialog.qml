import QtQuick
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

// Roon's Displays dialog (from the volume popup): per display Display now / Start on playback / Don't start on playback,
// rename, and the Core's enabled and lyrics switches (shell/DisplayRows.qml), plus the Core's Web display URL.
Popup {
    id: root
    focus: true
    modal: true
    dim: true
    parent: Overlay.overlay
    anchors.centerIn: Overlay.overlay
    width: Math.min(500, parent ? parent.width - 48 : 500)
    padding: Style.spacingXL
    background: Rectangle { color: Theme.surfaceContainerHigh; radius: Style.cornerRadiusXL }
    Overlay.modal: Rectangle { color: Theme.withAlpha(Theme.scrim, 0.32) }
    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Style.expressiveDurations.expressiveEffects; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveEffects }
        NumberAnimation { property: "scale"; from: 0.94; to: 1; duration: Style.expressiveDurations.expressiveFastSpatial; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveDefaultSpatial }
    }
    exit: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Style.expressiveDurations.expressiveFastEffects; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveFastEffects } }

    readonly property var zone: Roon.currentZone
    function shotMenu() { rowsView.shotMenu(); }
    function shotRename() { rowsView.shotRename(); }

    contentItem: Column {
        Keys.onTabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        Keys.onBacktabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(false).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        spacing: Style.spacingL
        Column {
            width: parent.width
            spacing: Style.spacingL   // the headline to its supporting text, as in every DDialog
            LineText { text: "Displays"; font.pixelSize: Style.fontSizeXXLarge }
            LineText {
                width: parent.width
                visible: !!root.zone.name
                text: "Send now playing from " + (root.zone.name || "") + " to a display."
                color: Theme.onSurfaceVariant
                wrapMode: Text.WordWrap
                elide: Text.ElideNone
            }
        }
        Flickable {
            width: parent.width
            height: Math.min(rowsView.height, (root.parent ? root.parent.height : 800) - 380)
            contentHeight: rowsView.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height
            ScrollBar.vertical: ScrollBar { policy: parent.interactive ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
            DisplayRows { id: rowsView; width: parent.width }
        }
        ListRow {
            visible: Roon.webDisplayUrl !== ""
            width: parent.width
            height: 72
            first: true
            last: true
            interactive: false
            restColor: Theme.surfaceContainerLow
            Column {
                anchors.left: parent.left
                anchors.right: openBtn.left
                anchors.rightMargin: Style.spacingM
                anchors.verticalCenter: parent.verticalCenter
                LineText { text: "Web display URL"; font.pixelSize: Style.fontSizeSmall; color: Theme.onSurfaceVariant }
                LineText { width: parent.width; text: Roon.webDisplayUrl; font.weight: Style.fontWeightMedium }
            }
            LoomButton {
                id: openBtn
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                variant: "tonal"
                iconName: "open_in_new"
                text: "Open"
                buttonHeight: Style.buttonHeightXS
                onClicked: Ui.openExternal(Roon.webDisplayUrl)
            }
        }
        LoomButton { anchors.right: parent.right; variant: "text"; text: "Done"; onClicked: root.close() }
    }
}
