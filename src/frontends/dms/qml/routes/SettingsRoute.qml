import QtQuick
import QtCore
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

SettingsPage { target: win.current.args.tab || ""; onShowShortcuts: shortcutsDlg.open(); onSignInTo: service => shellA.signInTo(service) }
