import QtQuick
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

// Zone picker (Roon's popup_zone_picker): one row per zone with its icon, name (bold while it is the
// selected zone), now playing and a line per endpoint (name or "Unnamed", device line, private
// badge, not-available marker; an unnamed endpoint is a field). Footer: Pause all, Ungroup, and
// "Group" while the zone can be linked to something (dialog_group_zones).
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
    // Transfer and Group open Roon's own dialogs for the selected zone.
    signal openAudioSettings
    // The dialogs live beside the picker (PlayerBar), outside this popup.
    signal groupRequested(string zoneId)
    signal transferRequested(string zoneId)
    function openIn(m) {
        if (m === "transfer") { transferRequested(Roon.currentZoneId); return; }
        if (m === "group") { groupRequested(Roon.currentZoneId); return; }
        open();
    }
    ZoneIconMap { id: zoneIcons }
    // Roon's zone states, as words.
    function stateText(state) {
        return ({ playing: "Playing", paused: "Paused", loading: "Loading…", stopped: "Stopped" })[state] || "Stopped";
    }
    width: sheet ? Overlay.overlay.width : 340
    padding: Style.spacingS
    background: PopupSurface {}
    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Style.expressiveDurations.expressiveFastEffects }
        NumberAnimation { property: "scale"; from: 0.92; to: 1; duration: Style.expressiveDurations.expressiveSlowEffects; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveDefaultSpatial }
    }

    contentItem: Column {
        Keys.onTabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        Keys.onBacktabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(false).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        spacing: 2
        LineText {
            leftPadding: Style.spacingM
            topPadding: Style.spacingS
            bottomPadding: Style.spacingS
            text: "Zones"
            font.pixelSize: Style.fontSizeLarge
            font.weight: Style.fontWeightMedium
        }
        // Roon's empty picker: the link goes to Settings > Audio.
        LineText {
            visible: (Roon.zones || []).length === 0
            width: root.availableWidth
            leftPadding: Style.spacingM
            rightPadding: Style.spacingM
            bottomPadding: Style.spacingM
            textFormat: Text.StyledText
            text: "You don't have any zones! Go to <a href=\"audio\">Audio Setup</a> and configure your Audio devices."
            linkColor: Theme.primary
            wrapMode: Text.WordWrap
            elide: Text.ElideNone
            onLinkActivated: { root.close(); root.openAudioSettings(); }
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton; cursorShape: parent.hoveredLink ? Qt.PointingHandCursor : Qt.ArrowCursor }
        }
        Repeater {
            model: Roon.zones
            delegate: Rectangle {
                id: zoneRow
                required property var modelData
                readonly property bool current: modelData.id === Roon.currentZoneId
                readonly property real textWidth: root.availableWidth - Style.spacingM * 3 - 24 - playPause.width - Style.spacingS
                width: root.availableWidth
                height: Math.max(56, zoneCol.implicitHeight + Style.spacingM * 2)
                radius: Style.cornerRadiusM
                color: current ? Theme.secondaryContainer : "transparent"
                StateLayer { hovered: zm.containsMouse; pressed: zm.pressed }
                MouseArea {
                    id: zm
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { Roon.currentZoneId = zoneRow.modelData.id; root.close(); }
                }
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: Style.spacingM
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Style.spacingM
                    DIcon {
                        name: zoneIcons.symbol(zoneRow.modelData.iconKey || "default")
                        filled: zoneRow.modelData.state === "playing"
                        color: zoneRow.current ? Theme.onSecondaryContainer : Theme.onSurfaceVariant
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Column {
                        id: zoneCol
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        LineText {
                            text: zoneRow.modelData.name
                            width: zoneRow.textWidth
                            font.weight: zoneRow.current ? Style.fontWeightBold : Style.fontWeightMedium
                            color: zoneRow.current ? Theme.onSecondaryContainer : Theme.onSurface
                        }
                        LineText {
                            text: zoneRow.modelData.nowPlaying && zoneRow.modelData.nowPlaying.title ? zoneRow.modelData.nowPlaying.title + " · " + zoneRow.modelData.nowPlaying.artist
                                                               : root.stateText(zoneRow.modelData.state)
                            width: zoneRow.textWidth
                            font.pixelSize: Style.fontSizeSmall
                            color: zoneRow.current ? Theme.onSecondaryContainer : Theme.onSurfaceVariant
                        }
                        // One line per endpoint of the zone (a one-endpoint zone named after its endpoint shows its device line only).
                        Repeater {
                            model: zoneRow.modelData.outputs || []
                            delegate: EndpointLines {
                                required property var modelData
                                width: zoneRow.textWidth
                                output: modelData
                                renamable: true
                                nameColor: zoneRow.current ? Theme.onSecondaryContainer : Theme.onSurfaceVariant
                                lineColor: zoneRow.current ? Theme.onSecondaryContainer : Theme.onSurfaceVariant
                            }
                        }
                    }
                }
                // Play / pause this zone, whichever zone is selected (the transport commands take a zone).
                DIconButton {
                    id: playPause
                    anchors.right: parent.right
                    anchors.rightMargin: Style.spacingS
                    anchors.verticalCenter: parent.verticalCenter
                    icon: zoneRow.modelData.state === "playing" || zoneRow.modelData.state === "loading" ? "pause" : "play_arrow"
                    iconFilled: true
                    tooltip: (zoneRow.modelData.state === "playing" ? "Pause " : "Play ") + zoneRow.modelData.name
                    onClicked: Roon.muse("playpause", { zone: zoneRow.modelData.id })
                }
            }
        }
        Item { width: 1; height: Style.spacingXS }
        Rectangle {
            visible: !!Roon.raatEndpoint.compiled
            width: root.availableWidth
            height: 1
            color: Theme.outlineVariant
            opacity: 0.5
        }
        Rectangle {
            id: raatRow
            visible: !!Roon.raatEndpoint.compiled
            width: root.availableWidth
            height: 52
            radius: Style.cornerRadiusM
            color: "transparent"
            StateLayer { hovered: rm.containsMouse; pressed: rm.pressed }
            MouseArea {
                id: rm
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Roon.setRaatEndpointConfig({ enabled: !Roon.raatEndpoint.enabled })
            }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: Style.spacingM
                anchors.right: raatToggle.left
                anchors.rightMargin: Style.spacingS
                anchors.verticalCenter: parent.verticalCenter
                spacing: Style.spacingM
                DIcon {
                    name: "headphones"
                    color: Roon.raatEndpoint.running ? Theme.primary : Theme.onSurfaceVariant
                    anchors.verticalCenter: parent.verticalCenter
                }
                Column {
                    width: parent.width - 24 - Style.spacingM
                    anchors.verticalCenter: parent.verticalCenter
                    LineText {
                        width: parent.width
                        text: "This device (RAAT)"
                        font.weight: Style.fontWeightMedium
                    }
                    LineText {
                        width: parent.width
                        text: Roon.raatEndpoint.running ? "Active · " + (Roon.raatEndpoint.backend || "pipewire") : "Off"
                        font.pixelSize: Style.fontSizeSmall
                        color: Theme.onSurfaceVariant
                    }
                }
            }
            DToggle {
                id: raatToggle
                anchors.right: parent.right
                anchors.rightMargin: Style.spacingS
                anchors.verticalCenter: parent.verticalCenter
                checked: !!Roon.raatEndpoint.enabled
                onToggled: on => Roon.setRaatEndpointConfig({ enabled: on })
            }
        }
        Item { width: 1; height: Style.spacingXS; visible: footerRow.visible }
        // Roon's zone picker footer: Pause all (every zone that can pause; the daemon loops over them).
        Row {
            id: footerRow
            visible: (Roon.zones || []).some(z => z.state === "playing")
                     || (Roon.currentZone.outputs || []).length > 1
                     || !!Roon.currentZone.canGroup
            anchors.right: parent.right
            spacing: Style.spacingS
            DButton {
                visible: (Roon.zones || []).some(z => z.state === "playing")
                variant: "text"
                iconName: "pause"
                text: "Pause all"
                onClicked: { Roon.muse("pauseAllZones"); root.close(); }
            }
            DButton {
                visible: (Roon.currentZone.outputs || []).length > 1
                variant: "outlined"
                iconName: "call_split"
                text: "Ungroup"
                onClicked: { Roon.ungroupCurrent(); root.close(); }
            }
            // Roon's "Group": only while the selected zone's first endpoint has a link candidate.
            DButton {
                visible: !!Roon.currentZone.canGroup
                variant: "tonal"
                iconName: "join"
                text: "Group"
                onClicked: { root.close(); root.groupRequested(Roon.currentZoneId); }
            }
        }
    }
}
