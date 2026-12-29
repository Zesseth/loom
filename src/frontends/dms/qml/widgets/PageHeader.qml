import QtQuick
import Loom
import qs.DCommon.Common

// Roon's big serif page title with a count line under it.
Column {
    property alias title: titleText.text
    property alias subtitle: subtitleText.text
    property int titleSize: Ui.compact ? Style.fontSizeDisplay : Style.fontSizeDisplayLarge
    // > 0: the title line keeps this height (text centred in it) whichever face the title
    // takes (serif for Latin, sans for CJK), so what sits under it doesn't move between titles.
    property real titleHeight: 0
    spacing: Style.spacingXS
    // On compact windows the title wraps to two lines inside the window (the page margins taken off)
    // instead of running past its edge. Not tied to the parent's width: a Column that sizes itself
    // from its children would loop.
    readonly property real maxTitleWidth: Window.width > 0 ? Window.width - 72 : 10000

    LineText {
        id: titleText
        width: Ui.compact ? parent.maxTitleWidth : implicitWidth
        wrapMode: Ui.compact ? Text.WordWrap : Text.NoWrap
        maximumLineCount: 2
        height: parent.titleHeight > 0 ? parent.titleHeight : implicitHeight
        font.family: Ui.displayFamily(text)
        font.weight: Ui.displayWeight(text)
        font.pixelSize: parent.titleSize
        color: Style.onSurface
        renderType: Text.QtRendering
    }
    LineText {
        id: subtitleText
        visible: text !== ""
        color: Style.onSurfaceVariant
    }
}
