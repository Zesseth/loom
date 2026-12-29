import QtQuick
import QtCore
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

NugsTracksPage { tracks: win.current.args.tracks || []; onTrackMenu: (oid, item) => win.openTrackMenu(oid, item, { context: "search" }) }
