import QtQuick
import QtQuick.Controls.Basic
import qs.DCommon.Widgets
import Loom
import qs.DCommon.Common

// Roon's Now Playing "Customize": the pages in order (drag the handle to reorder), each with a
// switch; the Now playing page's background (album art / artist photo); "Show track format".
// Saved at once in Roon's own nowplaying_pages_v2 shape ({type, bg, checked}).
Popup {
    id: root
    focus: true
    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(440, parent ? parent.width - 48 : 440)
    // A short window scrolls the list instead of pushing Done off screen.
    height: Math.min(implicitHeight, Overlay.overlay ? Overlay.overlay.height - 48 : implicitHeight)
    padding: Style.spacingXL
    background: Rectangle { color: Theme.surfaceContainerHigh; radius: Style.cornerRadiusXL }
    Overlay.modal: Rectangle { color: Theme.withAlpha(Theme.scrim, 0.32) }

    readonly property var names: ({
        Nowplaying: "Album art", Disc: "Disc art", Lyrics: "Lyrics", Composition: "Composition description",
        Review: "Album review", Bio: "Artist bio", Credits: "Track credits", Clean: "Artist photo"
    })
    readonly property real rowH: 56

    onAboutToShow: {
        pages.clear();
        for (const p of Roon.nowPlayingPages)
            pages.append({ type: String(p.type), bg: p.bg === null || p.bg === undefined ? "" : String(p.bg), checked: !!p.checked });
        // Roon's dialog lists all eight pages; one missing from the stored list joins at the end, off.
        const have = Roon.nowPlayingPages.map(p => String(p.type));
        for (const t of Object.keys(root.names))
            if (have.indexOf(t) < 0) pages.append({ type: t, bg: "", checked: false });
    }
    function save() {
        const out = [];
        for (let i = 0; i < pages.count; i++) {
            const p = pages.get(i);
            out.push({ type: p.type, bg: p.bg === "" ? null : p.bg, checked: p.checked });
        }
        Roon.nowPlayingPages = out;
    }

    ListModel { id: pages }

    contentItem: Flickable {
        Keys.onTabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        Keys.onBacktabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(false).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        implicitHeight: body.implicitHeight
        contentHeight: body.implicitHeight
        clip: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: body.implicitHeight > height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
        Column {
            id: body
            width: parent.width
            spacing: Style.spacingL
            LineText { text: "Customize"; font.pixelSize: Style.fontSizeXXLarge }
            LineText {
                width: parent.width
                text: "Pages to show, in this order."
                color: Theme.onSurfaceVariant
                wrapMode: Text.WordWrap
            }

            ListView {
                id: list
                width: parent.width
                height: contentHeight
                interactive: false
                model: pages
                moveDisplaced: Transition { NumberAnimation { property: "y"; duration: Style.expressiveDurations.expressiveFastSpatial; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveFastSpatial } }
                delegate: DropArea {
                    id: slot
                    required property int index
                    required property string type
                    required property string bg
                    required property bool checked
                    readonly property bool shown: !!root.names[type]
                    width: list.width
                    height: shown ? root.rowH + (type === "Nowplaying" && checked ? bgGroup.height + Style.spacingS : 0) : 0
                    visible: shown
                    onEntered: drag => {
                        const from = drag.source.from;
                        if (from !== slot.index) {
                            pages.move(from, slot.index, 1);
                            root.save();
                        }
                    }

                    Rectangle {
                        id: row
                        readonly property int from: slot.index
                        width: slot.width
                        height: slot.height
                        radius: Style.cornerRadiusM
                        color: handle.drag.active ? Theme.surfaceContainerHighest : "transparent"
                        Drag.active: handle.drag.active
                        Drag.source: row
                        Drag.hotSpot.x: 24
                        Drag.hotSpot.y: root.rowH / 2
                        states: State {
                            when: handle.drag.active
                            ParentChange { target: row; parent: list }
                            PropertyChanges { row.z: 10 }
                        }

                        Row {
                            x: 0
                            height: root.rowH
                            spacing: Style.spacingS
                            DIcon {
                                size: Style.iconSize
                                color: Theme.onSurfaceVariant
                                anchors.verticalCenter: parent.verticalCenter
                                name: "drag_indicator"
                                MouseArea {
                                    id: handle
                                    anchors.fill: parent
                                    anchors.margins: -10
                                    cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                                    drag.target: row
                                preventStealing: true   // the list's Flickable must not take the drag
                                    drag.axis: Drag.YAxis
                                    onReleased: { row.x = 0; row.y = 0; }
                                }
                            }
                            DToggle {
                                anchors.verticalCenter: parent.verticalCenter
                                checked: slot.checked
                                onToggled: on => { pages.setProperty(slot.index, "checked", on); root.save(); }
                            }
                            LineText {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.names[slot.type] || slot.type
                                font.pixelSize: Style.fontSizeLarge
                            }
                        }
                        // Roon's "Now playing" page: album art behind it, or the artist's photo.
                        ConnectedButtonGroup {
                            id: bgGroup
                            visible: slot.type === "Nowplaying" && slot.checked
                            x: 24 + Style.spacingS
                            y: root.rowH
                            buttonHeight: Style.buttonHeightXS
                            value: slot.bg === "Artist" ? "Artist" : "Album"
                            options: [{ text: "Album art", value: "Album" }, { text: "Artist photo", value: "Artist" }]
                            onSelected: v => { pages.setProperty(slot.index, "bg", v); root.save(); }
                        }
                    }
                }
            }

            Rectangle { width: parent.width; height: 1; color: Theme.outlineVariant }
            Row {
                spacing: Style.spacingS
                DToggle {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Roon.nowPlayingFormat
                    onToggled: on => Roon.nowPlayingFormat = on
                }
                LineText { anchors.verticalCenter: parent.verticalCenter; text: "Show track format"; font.pixelSize: Style.fontSizeLarge }
            }
            Row {
                spacing: Style.spacingS
                DToggle {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: !!Roon.prefs.nowPlayingRotateArt
                    onToggled: on => Roon.setPref("nowPlayingRotateArt", on)
                }
                LineText { anchors.verticalCenter: parent.verticalCenter; text: "Album art: Cycle through gallery"; font.pixelSize: Style.fontSizeLarge }
            }

            LoomButton {
                anchors.right: parent.right
                variant: "text"
                text: "Done"
                onClicked: root.close()
            }
        }
    }
}
