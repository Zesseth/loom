import QtQuick
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

// Roon's profile popup: every profile on the Core (the current one first and in
// primary), click another to switch; then Settings. M3E menu container.
Popup {
    id: root
    focus: true

    // Compact windows (under 600 dp): a bottom sheet over a scrim instead of a popover at its button.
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
    signal openSettings
    signal manageProfiles

    padding: Style.spacingXS
    margins: sheet ? 0 : Style.spacingS   // the phone sheet is full width: window margins pushed it past the edge
    width: sheet ? Overlay.overlay.width : 280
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
        id: row
        property bool first: false
        property bool last: false
        property bool current: false
        signal clicked
        width: parent ? parent.width : 0
        topLeftRadius: first ? Style.cornerRadiusM : Style.cornerRadiusXS
        topRightRadius: topLeftRadius
        bottomLeftRadius: last ? Style.cornerRadiusM : Style.cornerRadiusXS
        bottomRightRadius: bottomLeftRadius
        color: current ? Theme.secondaryContainer : "transparent"
        StateLayer {
            radius: row.topLeftRadius
            stateColor: row.current ? Theme.onSecondaryContainer : Theme.onSurface
            hovered: area.containsMouse
            pressed: area.pressed
        }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: row.clicked() }
    }

    contentItem: Column {
        Keys.onTabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        Keys.onBacktabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(false).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        spacing: 2
        Repeater {
            id: profiles
            model: Roon.profiles
            delegate: MenuRow {
                id: prow
                required property var modelData
                required property int index
                height: 56
                first: index === 0
                current: !!modelData && modelData.id === Roon.profileId
                onClicked: {
                    if (!current)
                        Roon.chooseProfile(modelData.id);
                    root.close();
                }
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: Style.spacingM
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Style.spacingM
                    CoverArt {
                        width: 40; height: 40
                        anchors.verticalCenter: parent.verticalCenter
                        circle: true
                        requestSize: 80
                        imageKey: prow.modelData ? prow.modelData.image || "" : ""
                        placeholderIcon: "person"
                    }
                    LineText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.width - 40 - Style.spacingM * 3 - root.padding * 2
                        text: prow.modelData ? prow.modelData.name : ""
                        font.pixelSize: Style.fontSizeLarge
                        font.weight: prow.current ? Style.fontWeightBold : Font.Normal
                        color: prow.current ? Theme.onSecondaryContainer : Theme.onSurface
                    }
                }
            }
        }
        // Roon's "Manage profiles" link (popups.broo:753): Settings, Profiles.
        MenuRow {
            visible: Roon.features.profileEdit
            height: visible ? 48 : 0
            first: profiles.count === 0
            last: false
            onClicked: { root.close(); root.manageProfiles(); }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: Style.spacingM
                anchors.verticalCenter: parent.verticalCenter
                spacing: Style.spacingM
                Item {
                    width: 40; height: 24
                    anchors.verticalCenter: parent.verticalCenter
                    DIcon { anchors.centerIn: parent; name: "manage_accounts"; color: Theme.onSurfaceVariant }
                }
                LineText { anchors.verticalCenter: parent.verticalCenter; text: "Manage profiles"; font.pixelSize: Style.fontSizeLarge }
            }
        }
        MenuRow {
            height: 48
            first: false
            last: true
            onClicked: { root.close(); root.openSettings(); }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: Style.spacingM
                anchors.verticalCenter: parent.verticalCenter
                spacing: Style.spacingM
                Item {
                    width: 40; height: 24
                    anchors.verticalCenter: parent.verticalCenter
                    DIcon { anchors.centerIn: parent; name: "settings"; color: Theme.onSurfaceVariant }
                }
                LineText { anchors.verticalCenter: parent.verticalCenter; text: "Settings"; font.pixelSize: Style.fontSizeLarge }
            }
        }
    }
}
