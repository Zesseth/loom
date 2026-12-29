import QtQuick
import QtQuick.Controls.Basic
import qs.DCommon.Widgets
import Loom
import qs.DCommon.Common

// M3 Expressive navigation rail, standing in for Roon's sidebar. Same
// destinations and sections as Roon (docs/roon-app-reference.md); expanded
// 248 wide, collapsed 96 with icon + label, a Search FAB on top.
Item {
    id: root
    property string currentPage
    property bool expanded: true
    // Compact windows: shown as a modal navigation drawer with its own surface.
    property bool modal: false
    signal openPlaylist(string oid)
    signal newPlaylist
    signal newSmartPlaylist
    signal navigateTo(string page)
    signal search
    signal toggle
    // Roon's sidebar bottom bar (home.broo:4842-4930): forward, background work, notifications, bookmarks, settings, profile, More.
    property bool canForward: false
    signal forward
    signal openSettings
    signal openAlerts
    signal openNotifications
    signal showMenu(string which, var anchorItem)

    // Expand/collapse: everything inside is laid out for the target width at once
    // (layoutWidth), and only the rail's visible width moves, clipped, so items never squeeze
    // or slide sideways mid-way. The width (which the page pane follows) eases without
    // overshoot, so the pane edge doesn't bounce past where it ends.
    readonly property real layoutWidth: expanded ? 248 : 96
    width: layoutWidth
    clip: true
    Behavior on width { NumberAnimation { duration: Style.expressiveDurations.expressiveFastSpatial; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveDefaultSpatial } }

    // The active destination is scrolled into view when the page changes (or the rail
    // switches mode), e.g. My Live Radio below the fold.
    function revealActive() {
        for (let i = 0; i < col.children.length; i++) {
            const it = col.children[i];
            if (it.active === true && it.visible) {
                const top = it.y + col.y, bottom = top + it.height;
                if (top < flick.contentY)
                    flick.contentY = Math.max(0, top - Style.spacingS);
                else if (bottom > flick.contentY + flick.height)
                    flick.contentY = Math.min(flick.contentHeight - flick.height, bottom - flick.height + Style.spacingS);
                return;
            }
        }
    }
    onCurrentPageChanged: Qt.callLater(revealActive)
    onExpandedChanged: Qt.callLater(revealActive)

    component SectionLabel: LineText {
        visible: root.expanded
        height: visible ? implicitHeight : 0
        leftPadding: Style.spacingL
        topPadding: Style.spacingL
        bottomPadding: Style.spacingXS
        font.pixelSize: Style.fontSizeSmall
        font.weight: Style.fontWeightMedium
        color: Theme.onSurfaceVariant
    }
    component Divider: Rectangle {
        visible: !root.expanded
        width: 40
        height: visible ? 1 : 0
        anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
        color: Theme.outlineVariant
    }

    Rectangle {
        visible: root.modal
        anchors.fill: parent
        anchors.topMargin: Style.spacingM
        anchors.bottomMargin: Style.spacingM
        anchors.rightMargin: Style.spacingM
        radius: Style.cornerRadiusXL
        color: Theme.surfaceContainerLow
    }
    Column {
        id: top
        width: root.layoutWidth
        topPadding: Style.spacingM
        spacing: Style.spacingM

        Item {
            width: parent.width
            height: 48
            LoomIconButton {
                id: menuButton
                // Expanded: centred on the item icons' column (x 40), like the FAB's icon.
                x: root.expanded ? Style.spacingM + 16 + Style.iconSize / 2 - width / 2 : (parent.width - width) / 2
                anchors.verticalCenter: parent.verticalCenter
                iconName: root.expanded ? "menu_open" : "menu"
                tooltipText: "Navigation (Ctrl+\\)"
                onClicked: root.toggle()
            }
            LineText {
                visible: root.expanded
                anchors.left: menuButton.right
                anchors.leftMargin: Style.spacingXS
                anchors.verticalCenter: parent.verticalCenter
                text: Roon.arcMode ? "Loom ARC" : "Loom"
                font.family: Theme.displayFontFamily
                font.pixelSize: 28
                renderType: Text.QtRendering
                // Roon's sidebar header: a click scrolls the sidebar back to the top.
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: flick.contentY = 0 }
            }
        }

        // Extended FAB (tonal) for search; collapses to a plain 56 FAB.
        Rectangle {
            id: fab
            x: root.expanded ? Style.spacingM : (parent.width - width) / 2
            width: root.expanded ? fabRow.implicitWidth + Style.spacingL * 2 : 56
            height: 56
            radius: Style.cornerRadiusL
            color: Theme.primaryContainer
            activeFocusOnTab: true
            Keys.onPressed: ev => { if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter || ev.key === Qt.Key_Space) { root.search(); ev.accepted = true; } }
            Rectangle { visible: fab.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: Style.cornerRadiusL + 3; color: "transparent"; border.width: 2; border.color: Theme.primary }
            // Icon at 16, label 8 after it: the same columns as the rail items below.
            Row {
                id: fabRow
                anchors.centerIn: parent
                spacing: Style.spacingS
                DIcon { size: Style.iconSize; name: "search"; color: Theme.onPrimaryContainer; anchors.verticalCenter: parent.verticalCenter }
                LineText {
                    visible: root.expanded
                    text: "Search"
                    font.weight: Style.fontWeightMedium
                    color: Theme.onPrimaryContainer
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            StateLayer { id: fabMouse; stateColor: Theme.onPrimaryContainer; anchors.fill: parent; onClicked: root.search() }
            Loader { active: fabMouse.containsMouse && !fabMouse.pressed; sourceComponent: Item { DTooltip { target: fab; text: "Search (Ctrl+F)" } } }
        }
    }

    Flickable {
        id: flick
        anchors.top: top.bottom
        anchors.topMargin: Style.spacingS
        anchors.bottom: bottomBar.visible ? bottomBar.top : parent.bottom
        width: root.layoutWidth
        contentHeight: col.height + Style.spacingL
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        SmoothWheel {}

        Column {
            id: col
            x: root.expanded ? Style.spacingM : 0
            width: parent.width - x * 2
            spacing: root.expanded ? 0 : 4

            SectionLabel { text: "Browse" }
            RailItem { expanded: root.expanded; icon: "home"; text: "Home"; active: root.currentPage === "home"; onClicked: root.navigateTo("home") }
            RailItem { expanded: root.expanded; icon: "category"; text: "Genres"; active: root.currentPage === "genres"; onClicked: root.navigateTo("genres") }
            // Signed-in streaming services, as in Roon's Browse section.
            Repeater {
                model: Roon.services
                delegate: RailItem {
                    required property var modelData
                    expanded: root.expanded
                    icon: "stream"
                    text: modelData.name
                    active: root.currentPage === "service:" + modelData.id
                    onClicked: root.navigateTo("service:" + modelData.id)
                }
            }
            RailItem { expanded: root.expanded; icon: "radio"; text: "Live Radio"; active: root.currentPage === "liveradio"; onClicked: root.navigateTo("liveradio") }
            RailItem { expanded: root.expanded; icon: "schedule"; text: "Listen Later"; active: root.currentPage === "listenlater"; onClicked: root.navigateTo("listenlater") }
            RailItem { expanded: root.expanded; icon: "sell"; text: "Tags"; active: root.currentPage === "tags" || root.currentPage === "tag"; onClicked: root.navigateTo("tags") }
            RailItem { visible: Roon.features.history; expanded: root.expanded; icon: "history"; text: "History"; active: root.currentPage === "history"; onClicked: root.navigateTo("history") }
            RailItem { visible: Roon.features.arcOffline; expanded: root.expanded; icon: "download"; text: "Downloads"; active: root.currentPage === "downloads" || root.currentPage === "smartdownloads"; onClicked: root.navigateTo("downloads") }

            Divider {}
            SectionLabel { text: "My Library" }
            RailItem { expanded: root.expanded; icon: "album"; text: "Albums"; active: root.currentPage === "albums"; onClicked: root.navigateTo("albums") }
            RailItem { expanded: root.expanded; icon: "person"; text: "Artists"; active: root.currentPage === "artists"; onClicked: root.navigateTo("artists") }
            RailItem { expanded: root.expanded; icon: "music_note"; text: "Tracks"; active: root.currentPage === "tracks"; onClicked: root.navigateTo("tracks") }
            RailItem { expanded: root.expanded; icon: "piano"; text: "Composers"; active: root.currentPage === "composers"; onClicked: root.navigateTo("composers") }
            RailItem { expanded: root.expanded; icon: "library_music"; text: "Compositions"; active: root.currentPage === "compositions"; onClicked: root.navigateTo("compositions") }
            RailItem { expanded: root.expanded; icon: "podcasts"; text: "My Live Radio"; active: root.currentPage === "myliveradio"; onClicked: root.navigateTo("myliveradio") }
            RailItem { expanded: root.expanded; icon: "folder"; text: "Folders"; active: root.currentPage === "folders"; onClicked: root.navigateTo("folders") }

            Divider {}
            // Roon's "PLAYLISTS >" header: the label opens My Playlists, "+" is the New menu,
            // "⋯" the rail list's own sort (Roon keeps it apart from the page's).
            Item {
                width: parent.width
                height: root.expanded && Roon.playlistsInRail ? 44 : 0
                visible: root.expanded && Roon.playlistsInRail
                Item {
                    // Label and buttons share one centre line below the section gap.
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 32
                    // "PLAYLISTS >": label and chevron are one link, like Roon's.
                    Item {
                        id: plLink
                        height: parent.height
                        width: plLinkRow.width
                        readonly property color tint: plLinkMouse.containsMouse ? Theme.primary : Theme.onSurfaceVariant
                        Row {
                            id: plLinkRow
                            height: parent.height
                            leftPadding: Style.spacingL
                            LineText {
                                id: plLabel
                                height: parent.height
                                verticalAlignment: Text.AlignVCenter
                                text: "Playlists"
                                font.pixelSize: Style.fontSizeSmall
                                font.weight: Style.fontWeightMedium
                                color: plLink.tint
                            }
                            DIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: "chevron_right"
                                size: Style.iconSizeSmall
                                color: plLink.tint
                            }
                        }
                        MouseArea {
                            id: plLinkMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.navigateTo("playlists")
                        }
                    }
                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        LoomIconButton {
                            id: plAdd
                            iconName: "add"; iconSize: Style.iconSizeMedium; buttonSize: 32
                            tooltipText: "New"
                            onClicked: root.openMenu(plAddMenu, plAdd)
                        }
                        LoomIconButton {
                            id: plMoreButton
                            iconName: "more_horiz"; iconSize: Style.iconSizeMedium; buttonSize: 32
                            tooltipText: "Sort"
                            onClicked: root.openMenu(plSortMenu, plMoreButton)
                        }
                    }
                }
            }
            RailItem {
                visible: !root.expanded && Roon.playlistsInRail
                expanded: false
                icon: "queue_music"
                text: "Playlists"
                active: root.currentPage === "playlists"
                onClicked: root.navigateTo("playlists")
            }
            Repeater {
                model: root.expanded && Roon.playlistsInRail ? Roon.railPlaylists : null
                delegate: RailItem {
                    required property string title
                    required property bool smart
                    required property string oid
                    expanded: true
                    onClicked: root.openPlaylist(oid)
                    icon: smart ? "auto_awesome_motion" : "queue_music"
                    text: title
                    smart: smart
                }
            }
            // Roon's bottom row while full screen (sidebar_exit_fullscreen).
            Divider { visible: root.fullScreen }
            RailItem { visible: root.fullScreen; expanded: root.expanded; icon: "fullscreen_exit"; text: "Exit full screen"; onClicked: root.exitFullScreen() }
        }
    }
    // The bottom bar: shown while the rail is expanded (the collapsed rail has no room for seven buttons).
    readonly property bool working: !!Roon.alerts.working || !!Roon.exportRun.running
    Rectangle {
        id: bottomBar
        visible: root.expanded
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: root.layoutWidth
        height: 52
        color: "transparent"
        Rectangle { anchors.top: parent.top; width: parent.width - Style.spacingXL; x: Style.spacingM; height: 1; color: Theme.outlineVariant }
        Row {
            anchors.centerIn: parent
            spacing: 0
            LoomIconButton { iconName: "arrow_forward"; tooltipText: "Forward"; buttonSize: 36; iconSize: Style.iconSizeMedium; enabled: root.canForward; onClicked: root.forward() }
            LoomIconButton {
                visible: (Roon.alerts.total || 0) > 0 || root.working
                iconName: (Roon.alerts.count || 0) > 0 ? "warning" : "sync"
                iconColor: (Roon.alerts.count || 0) > 0 ? Theme.error : Theme.onSurfaceVariant
                tooltipText: (Roon.alerts.count || 0) > 0 ? "Alerts" : "Background work"
                buttonSize: 36; iconSize: Style.iconSizeMedium
                onClicked: root.openAlerts()
            }
            LoomIconButton { visible: !!Roon.coreMessages.hasMessages; iconName: "notifications"; tooltipText: "Notifications"; buttonSize: 36; iconSize: Style.iconSizeMedium; onClicked: root.openNotifications() }
            LoomIconButton { id: bbBookmarks; visible: Roon.features.bookmarks; iconName: "bookmark"; tooltipText: "Bookmarks"; buttonSize: 36; iconSize: Style.iconSizeMedium; onClicked: root.showMenu("bookmarks", bbBookmarks) }
            LoomIconButton { iconName: "settings"; tooltipText: "Settings"; buttonSize: 36; iconSize: Style.iconSizeMedium; onClicked: root.openSettings() }
            // The profile's picture (Roon's sidebar avatar), in the same box as the buttons beside it.
            LoomIconButton {
                id: bbProfile
                readonly property var me: (Roon.profiles || []).find(p => p.id === Roon.profileId) || null
                placeholderIcon: "account_circle"; imageKey: me ? me.image || "" : ""; tooltipText: me ? me.name : "Profile"
                buttonSize: 36; iconSize: Style.iconSizeMedium
                onClicked: root.showMenu("profile", bbProfile)
            }
            LoomIconButton { id: bbMore; iconName: "more_horiz"; tooltipText: "More"; buttonSize: 36; iconSize: Style.iconSizeMedium; onClicked: root.showMenu("more", bbMore) }
        }
    }
    property bool fullScreen: false
    signal exitFullScreen

    readonly property var playlistSort: Roon.railPlaylistsSort
    // Screenshot hook (Main.playlistHook): "add" or "sort".
    function openPlaylistMenu(which) {
        if (which === "add") plAdd.clicked();
        else plMoreButton.clicked();
    }
    function openMenu(menu, button) {
        // Right edge under the button's right edge; the popup's margins keep it in the window.
        const p = button.mapToItem(root, button.width, button.height + Style.spacingXS);
        menu.x = Math.max(Style.spacingS, p.x - menu.width);
        menu.y = p.y;
        menu.open();
    }
    ActionMenu {
        id: plAddMenu
        // Roon's rail "+": New Playlist, New Smart Playlist.
        items: [{ text: "New Playlist", icon: "playlist_add", action: "playlist" }]
            .concat(Roon.features.smartPlaylists ? [{ text: "New Smart Playlist", icon: "auto_awesome_motion", action: "smart" }] : [])
        onTriggered: action => { if (action === "playlist") root.newPlaylist(); else if (action === "smart") root.newSmartPlaylist(); }
    }
    ActionMenu {
        id: plSortMenu
        readonly property var names: ({ name: "Name", tracks: "Track count", length: "Length", modified: "Date modified" })
        items: [{ text: "Sort by", header: true }].concat(["name", "tracks", "length", "modified"].map(k => ({
            text: names[k], action: k, checked: root.playlistSort.key === k,
            trailingIcon: root.playlistSort.key === k ? (root.playlistSort.ascending ? "arrow_upward" : "arrow_downward") : ""
        })))
        onTriggered: key => Roon.sortPlaylists("rail", key)
    }
}
