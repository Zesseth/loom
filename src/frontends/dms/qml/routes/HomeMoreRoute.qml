import QtQuick
import QtCore
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

HomeMorePage {
    title: win.current.args.title || ""
    rows: win.current.args.rows || []
    onOpenAlbum: key => win.openAlbum(key)
    onOpenArtist: key => win.openArtist(key)
    onOpenPlaylist: oid => win.openPlaylist(oid)
}
