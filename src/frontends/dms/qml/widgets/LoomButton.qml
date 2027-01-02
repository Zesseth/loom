import QtQuick
import Loom
import qs.DCommon.Common
import qs.DCommon.Widgets

// The library's DButton with what Loom adds: the icon after the label (a button that opens a menu), a round
// shape when there is no label, and on compact windows a touch area of 44 px each way around the same look.
DButton {
    id: root
    property bool iconTrailing: false
    // A control of a page's toolbar (sort, Select, Filter, More): a neutral fill at rest, as in DMS's Files, so the accent
    // is left to what is selected and to the page's actions. Only for "tonal"; switched on, such a button is "filled".
    property bool quiet: false
    readonly property bool resting: quiet && variant === "tonal" && !danger

    maximumWidth: text === "" ? buttonHeight : Infinity
    backgroundColor: resting ? Style.chipSurfaceNested : variant === "tonal" ? (danger ? Style.errorContainer : Style.secondaryContainer)
        : variant === "filled" ? (danger ? Style.error : Style.buttonBg) : "transparent"
    textColor: resting ? Style.onSurface : variant === "tonal" ? (danger ? Style.onErrorContainer : Style.onSecondaryContainer)
        : variant === "filled" ? (danger ? Style.onError : Style.buttonText) : danger ? Style.error : Style.primary
    LayoutMirroring.enabled: iconTrailing !== I18n.isRtl
    TouchArea { button: root }
    TooltipOnce { button: root }
}
