import QtQuick
import QtCore
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

PlaylistsPage {
    onOpenPlaylist: oid => win.openPlaylist(oid)
    onItemMenu: (kind, oid, item, hint) => win.openItemMenu(kind, oid, item, hint)
    onPlaylistMenu: (oid, item) => playlistActions.openMenu(oid, item, true)
    onNewPlaylist: playlistActions.newPlaylist()
    onNewSmartPlaylist: playlistActions.newSmartPlaylist()
    onNewFolder: parentId => playlistActions.newFolder(parentId)
    onRenameFolder: (fid, name) => playlistActions.renameFolder(fid, name)
}
