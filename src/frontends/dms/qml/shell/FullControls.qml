import QtQuick
import qs.DCommon.Common
import qs.DCommon.Widgets
import Loom

// The full view's controls, after dux-music's side layout: the seek bar over its times, the transport between shuffle and
// loop, then Roon's volume and zone on one side, signal path, lyrics and queue on the other. `bar` is the PlayerBar, which
// has the popups. `brief`: the seek bar and the transport only.
Column {
    id: root
    property var bar
    property bool brief: false
    property bool shown: true
    property bool lyricsOpen: false
    signal toggleLyrics
    readonly property Item zoneAnchor: zoneButton
    readonly property Item volumeAnchor: volumeButton
    readonly property Item signalAnchor: signalLight
    spacing: Style.spacingM

    component ToggleButton: LoomIconButton {
        property bool on: false
        buttonSize: Style.buttonHeightS
        iconFilled: on
        iconColor: on ? Style.primary : Style.onSurface
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    }
    Column {
        width: parent.width
        spacing: Style.spacingXS
        DSeekbar {
            width: parent.width
            length: root.bar.np.length || 0
            position: Roon.position
            playing: root.bar.playing
            shown: root.shown
            waveform: Roon.waveform
            onSeekRequested: s => Roon.seek(s)
        }
        Item {
            width: parent.width
            height: elapsed.height
            LineText { id: elapsed; text: root.bar.np.title ? Ui.formatTime(Roon.position) : ""; font.pixelSize: Style.fontSizeSmall; color: Style.onSurfaceVariant }
            LineText { anchors.right: parent.right; text: root.bar.np.length ? Ui.formatTime(root.bar.np.length) : ""; font.pixelSize: Style.fontSizeSmall; color: Style.onSurfaceVariant }
        }
    }
    Item {
        width: parent.width
        height: Style.buttonHeightM
        readonly property var zone: root.bar.zone
        ToggleButton {
            visible: root.bar.trackMode
            anchors.left: parent.left
            on: !!parent.zone.shuffle
            iconName: "shuffle"
            tooltipText: "Shuffle"
            onClicked: Roon.setShuffle(!parent.zone.shuffle)
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.spacingS
            LoomIconButton { anchors.verticalCenter: parent.verticalCenter; buttonSize: 48; variant: "tonal"; iconName: "skip_previous"; iconFilled: true; tooltipText: "Previous (Ctrl+J)"; enabled: root.bar.zone.canPrevious !== false; onClicked: root.bar.previous() }
            PlayButton { bar: root.bar; width: 88; height: Style.buttonHeightM }
            LoomIconButton { visible: root.bar.stopShown; anchors.verticalCenter: parent.verticalCenter; buttonSize: 48; variant: "tonal"; iconName: "stop"; iconFilled: true; tooltipText: "Stop"; onClicked: Roon.stop() }
            LoomIconButton {
                anchors.verticalCenter: parent.verticalCenter
                buttonSize: 48; variant: "tonal"
                iconName: root.bar.skipOnly ? "fast_forward" : "skip_next"; iconFilled: true
                tooltipText: root.bar.skipOnly ? "Skip" : "Next (Ctrl+K)"
                enabled: root.bar.zone.canNext !== false || !!root.bar.zone.canSkip
                onClicked: root.bar.next()
            }
        }
        ToggleButton {
            visible: root.bar.trackMode
            anchors.right: parent.right
            on: !!parent.zone.loop && parent.zone.loop !== "disabled"
            iconName: parent.zone.loop === "loop_one" ? "repeat_one" : "repeat"
            tooltipText: parent.zone.loop === "loop_one" ? "Loop one" : parent.zone.loop === "loop" ? "Loop" : "Loop off"
            onClicked: root.bar.cycleLoop()
        }
    }
    Item {
        visible: !root.brief
        width: parent.width
        height: Style.buttonHeightS
        ToggleButton {
            id: volumeButton
            anchors.left: parent.left
            visible: !!root.bar.output
            iconName: root.bar.volumeIcon
            tooltipText: "Volume " + Ui.volumeText(root.bar.output)
            onClicked: root.bar.openVolume()
            DIcon { visible: !!root.bar.zone.sleepPendingAtTrackEnd; x: parent.width - width; name: "bedtime"; size: 14; filled: true; color: Style.tertiary }
        }
        LoomButton {
            id: zoneButton
            anchors.left: volumeButton.visible ? volumeButton.right : parent.left
            anchors.leftMargin: volumeButton.visible ? Style.spacingXS : 0
            anchors.verticalCenter: parent.verticalCenter
            variant: "tonal"
            iconName: root.bar.zone.device === "computer" ? "computer" : "speaker"
            text: root.bar.zone.name || "No zone"
            maximumWidth: Math.max(buttonHeight, ends.x - x - Style.spacingS)
            tooltipText: implicitWidth > maximumWidth ? text : ""
            onClicked: root.bar.openZones()
            ContextTap { onRequested: (x, y) => root.bar.openZoneMenu(x, y) }
        }
        Row {
            id: ends
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.spacingXS
            SignalChip { id: signalLight; visible: root.bar.signalShown; dotOnly: root.width < 480; sp: Roon.signalPath || ({}); anchors.verticalCenter: parent.verticalCenter; onClicked: root.bar.openSignalPath() }
            ToggleButton { visible: !!root.bar.np.title && !!Roon.lyrics.available; on: root.lyricsOpen; iconName: "lyrics"; tooltipText: Roon.lyrics.synced ? "Lyrics (real-time)" : "Lyrics"; onClicked: root.toggleLyrics() }
            ToggleButton { on: root.bar.queueOpen; iconName: "queue_music"; tooltipText: "Queue (Ctrl+E)"; onClicked: root.bar.toggleQueue() }
        }
    }
}
