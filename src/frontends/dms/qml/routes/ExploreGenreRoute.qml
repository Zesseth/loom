import QtQuick
import QtQuick.Controls.Basic
import QtCore
import qs.DCommon.Widgets
import Loom
import qs.DCommon.Common

// Discover's genre / decade view all (HM-57).
ViewAllAlbumsPage {
    header: win.current.args.header || ""
    title: win.current.args.title || ""
    albums: win.current.args.albums || []
    byYear: true
    onOpenAlbum: key => win.openAlbum(key)
}
