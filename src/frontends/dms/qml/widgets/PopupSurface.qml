import QtQuick
import Loom
import qs.DCommon.Common as DC
import qs.DCommon.Common

// Container of a popup that opens over the player bar or the page: one tone above the bar
// (surfaceContainerHighest) with the M3 level-2 shadow, so its edge reads in dark too.
Item {
    id: root
    property real radius: Style.cornerRadiusL
    DC.ElevationShadow {
        anchors.fill: parent
        level: DC.Style.elevationLevel2
        targetRadius: root.radius
        targetColor: Theme.surfaceContainerHighest
        borderWidth: 1
        borderColor: Theme.withAlpha(Theme.outlineVariant, Theme.isLight ? 0.5 : 0.8)
        shadowColor: Theme.withAlpha(Theme.shadow, Theme.isLight ? 0.22 : 0.6)
    }
}
