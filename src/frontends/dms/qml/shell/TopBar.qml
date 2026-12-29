import QtQuick
import QtQuick.Controls.Basic
import qs.DCommon.Widgets
import Loom
import qs.DCommon.Common

// Top of the content pane: back/forward (Roon's history arrows) on the left,
// bookmarks and the profile on the right. Search lives on the rail's FAB.
Item {
    id: root
    property var bookmarks: []
    signal addBookmark
    signal manageBookmarks
    signal openBookmark(int index)
    function showBookmarks() { bookmarkMenu.open(); }
    property bool canBack: false
    property bool canForward: false
    property bool showRefresh: false
    // Now Playing (Roon's Ctrl+S overlay): ✕ closes it, and the page puts its own switcher
    // where bookmarks and the profile sit.
    property bool closeMode: false
    // Compact windows: the navigation drawer's button leads the bar.
    property bool compact: false
    // The sidebar's bottom bar (Forward, background work, notifications, bookmarks, settings, profile, more) is on
    // screen. Roon draws those only there, and in the top bar only while the bar isn't showing (a collapsed
    // sidebar, a phone), never both (topbar.broo:574-685 / home.broo:4842-4930).
    property bool bottomBarShown: false
    signal openDrawer
    signal back
    signal close
    signal forward
    signal openSettings
    signal refresh
    // The overflow menu (Roon's ⋯ next to the gear).
    property bool fullScreen: false
    signal toggleFullScreen
    signal showShortcuts
    signal openAlerts
    // The sidebar bottom bar opens these menus from its own buttons, upward.
    function showMenuAt(which, item) {
        const m = which === "bookmarks" ? bookmarkMenu : which === "more" ? moreMenu : profileMenu;
        m.parent = item;
        const h = m.height > 0 ? m.height : m.implicitHeight;
        m.x = which === "profile" ? 0 : -(m.width > 0 ? m.width : m.implicitWidth) / 2;
        m.y = -h - Style.spacingS;
        m.open();
    }
    function openProfileMenu() { profileMenu.open(); }
    function openMoreMenu() { moreMenu.open(); }
    function openNotifications() { notifications.open(); }
    // Roon's share button on album and artist pages (topbar.share): {kind, oid, title} or null.
    property var shareTarget: null
    signal share
    // Year On Record: the gift beside the bell, whatever the sidebar shows; phones find it in the ⋯ menu.
    signal openYearOnRecord
    readonly property bool yearOnRecord: !!Roon.features.yearOnRecord && !!(Roon.libraryStatus && Roon.libraryStatus.yearOnRecord)
    signal openSettingsTab(string tab)
    // Background work (topbar.broo:431-466): a spinner while anything runs, the red alert when something
    // needs attention, the blue "Completed" when finished work waits to be seen.
    readonly property var alertItems: Roon.alerts.items || []
    readonly property bool working: !!Roon.alerts.working || !!Roon.exportRun.running
    readonly property bool completed: alertItems.some(a => a.complete)
    readonly property bool unreadMessages: !!Roon.coreMessages.unread

    height: 64

    Row {
        anchors.left: parent.left
        anchors.leftMargin: Style.spacingM
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.spacingS
        // The drawer's button; a dot while Roon's hamburger has one (alerts, work, unread messages).
        Item {
            visible: root.compact && !root.closeMode
            width: visible ? 40 : 0; height: 40
            anchors.verticalCenter: parent.verticalCenter
            LoomIconButton { anchors.centerIn: parent; iconName: "menu"; tooltipText: "Navigation"; onClicked: root.openDrawer() }
            Rectangle {
                visible: (Roon.alerts.count || 0) > 0 || root.working || root.unreadMessages
                x: parent.width - 12; y: 6
                width: 8; height: 8; radius: 4
                color: Theme.error
            }
        }
        LoomIconButton {
            iconName: root.closeMode ? "close" : "arrow_back"
            variant: "tonal"
            enabled: root.closeMode || root.canBack
            tooltipText: root.closeMode ? "Close (Ctrl+S)" : "Back (Ctrl+Left)"
            onClicked: root.closeMode ? root.close() : root.back()
        }
        LoomIconButton {
            visible: !root.closeMode && !root.compact && !root.bottomBarShown
            iconName: "arrow_forward"
            variant: "tonal"
            enabled: root.canForward
            tooltipText: "Forward (Ctrl+Right)"
            onClicked: root.forward()
        }
        // Roon shows Refresh on streaming service pages only.
        LoomIconButton { visible: root.showRefresh && !root.closeMode; iconName: "refresh"; variant: "tonal"; tooltipText: "Refresh (Ctrl+R)"; onClicked: root.refresh() }
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: Style.spacingM
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.spacingXS
        visible: !root.closeMode
        // Roon's share button on album and artist pages (opens the share dialog).
        LoomIconButton {
            visible: !!root.shareTarget && Roon.shareSupport.linkSharing !== false
            anchors.verticalCenter: parent.verticalCenter
            iconName: "share"
            tooltipText: "Share"
            onClicked: root.share()
        }
        LoomIconButton {
            visible: root.yearOnRecord && !root.compact
            anchors.verticalCenter: parent.verticalCenter
            iconName: "featured_seasonal_and_gifts"
            tooltipText: "Your Year On Record"
            onClicked: root.openYearOnRecord()
        }
        // Roon's notifications bell (topbar.notifications): Core messages, a dot while one is unread.
        Item {
            id: bell
            visible: !!Roon.coreMessages.hasMessages && !root.bottomBarShown
            width: visible ? Style.buttonHeightS : 0
            height: Style.buttonHeightS
            anchors.verticalCenter: parent.verticalCenter
            LoomIconButton { anchors.centerIn: parent; iconName: "notifications"; tooltipText: "Notifications"; onClicked: notifications.opened ? notifications.close() : notifications.open() }
            Rectangle { visible: root.unreadMessages; x: parent.width - 12; y: 6; width: 8; height: 8; radius: 4; color: Theme.error }
            NotificationsPopup { id: notifications; anchorItem: bell }
        }
        // Roon's background work icon (docs: Alerts): the spinner while work runs, the red warning when
        // something needs attention (badge: how many), the blue Completed when finished work waits.
        Item {
            id: alertButton
            visible: ((Roon.alerts.total || 0) > 0 || root.working || root.completed) && !root.bottomBarShown
            width: visible ? Style.buttonHeightS : 0
            height: Style.buttonHeightS
            anchors.verticalCenter: parent.verticalCenter
            readonly property int attention: Roon.alerts.count || 0
            LoomIconButton {
                anchors.centerIn: parent
                iconName: alertButton.attention > 0 ? "warning" : root.working ? "" : root.completed ? "task_alt" : "sync"
                iconFilled: alertButton.attention > 0
                iconColor: alertButton.attention > 0 ? Theme.error : root.completed && !root.working ? Theme.primary : Theme.onSurfaceVariant
                tooltipText: alertButton.attention > 0 ? "Alerts" : root.working ? "Background work" : root.completed ? "Completed" : "Background work"
                onClicked: root.openAlerts()
                DLoadingIndicator {
                    visible: alertButton.attention === 0 && root.working
                    running: visible
                    anchors.centerIn: parent
                    size: 24; 
                }
            }
            Rectangle {
                visible: alertButton.attention > 0
                x: parent.width - width
                y: 0
                width: Math.max(18, badgeText.implicitWidth + 8)
                height: 18
                radius: 9
                color: Theme.error
                LineText { id: badgeText; anchors.centerIn: parent; text: alertButton.attention; font.pixelSize: Style.fontSizeSmall - 1; font.weight: Style.fontWeightBold; color: Theme.onError }
            }
        }
        // Roon's ⋯: About, Keyboard shortcuts, Enter / Exit full screen.
        LoomIconButton {
            id: moreButton
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.bottomBarShown
            iconName: "more_horiz"
            tooltipText: "More"
            onClicked: moreMenu.opened ? moreMenu.close() : moreMenu.open()
            ActionMenu {
                id: moreMenu
                x: moreButton.width - width
                y: moreButton.height + Style.spacingS
                items: (root.yearOnRecord && root.compact ? [{ text: "Your Year On Record", icon: "featured_seasonal_and_gifts", action: "yearOnRecord" }] : []).concat([
                    // Roon's app menu entries (init.broo:338-348).
                    { text: "About", icon: "info", action: "about" },
                    { text: "Keyboard shortcuts", icon: "keyboard", action: "shortcuts" },
                    { text: root.fullScreen ? "Exit full screen" : "Enter full screen", icon: root.fullScreen ? "fullscreen_exit" : "fullscreen", action: "fullscreen" }
                ])
                onTriggered: action => {
                    if (action === "yearOnRecord") root.openYearOnRecord();
                    else if (action === "about") root.openSettingsTab("about");
                    else if (action === "shortcuts") root.showShortcuts();
                    else if (action === "fullscreen") root.toggleFullScreen();
                }
            }
        }
        // Roon's bookmarks: Add bookmark…, the saved ones (open that page), Manage bookmarks.
        LoomIconButton {
            id: bookmarkButton
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.bottomBarShown && Roon.features.bookmarks
            iconName: "bookmark"
            tooltipText: "Bookmarks (Ctrl+B)"
            onClicked: bookmarkMenu.opened ? bookmarkMenu.close() : bookmarkMenu.open()
            ActionMenu {
                id: bookmarkMenu
                x: bookmarkButton.width - width
                y: bookmarkButton.height + Style.spacingS
                items: [{ text: "Add bookmark…", icon: "bookmark_add", action: "add" }]
                    .concat(root.bookmarks.length ? [{ separator: true }] : [])
                    .concat(root.bookmarks.map((b, i) => ({ text: b.name, icon: "bookmark", action: "open:" + i })))
                    .concat(root.bookmarks.length ? [{ separator: true }, { text: "Manage bookmarks…", icon: "edit", action: "manage" }] : [])
                onTriggered: action => {
                    if (action === "add") root.addBookmark();
                    else if (action === "manage") root.manageBookmarks();
                    else if (action.startsWith("open:")) root.openBookmark(Number(action.substring(5)));
                }
            }
        }
        // The profile: the profile's picture in an icon button's box, on the row's centre line like the buttons beside it.
        LoomIconButton {
            id: avatar
            visible: !root.bottomBarShown
            anchors.verticalCenter: parent.verticalCenter
            readonly property var me: (Roon.profiles || []).find(p => p.id === Roon.profileId) || null
            placeholderIcon: "account_circle"
            imageKey: me ? me.image || "" : ""
            tooltipText: me ? me.name : "Profile"
            onClicked: profileMenu.opened ? profileMenu.close() : profileMenu.open()
            ProfileMenu {
                id: profileMenu
                x: avatar.width - width
                y: avatar.height + Style.spacingS
                onOpenSettings: root.openSettings()
                onManageProfiles: root.openSettingsTab("profiles")
            }
        }
    }
}
