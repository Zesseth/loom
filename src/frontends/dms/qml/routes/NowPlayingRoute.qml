import QtQuick
import QtCore
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

NowPlayingPage {
    topInset: topBar.height
    page: win.npPage
    onPageChosen: p => win.npPage = p
    onOpenAlbum: key => win.openAlbum(key)
    onOpenArtist: key => win.openArtist(key)
    onTrackMenu: (oid, item) => win.openTrackMenu(oid, item)
    onViewParts: id => queuePartsDlg.openFor(id)
}
