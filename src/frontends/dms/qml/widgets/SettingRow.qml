import QtQuick
import qs.DCommon.Widgets
import Loom
import qs.DCommon.Common

// One settings row (M3 list item): title + supporting text on the left, the row's own
// control on the right. Heights follow M3 list items: one line 56, two lines 72, taller
// only when the text wraps. A row is clickable only when the click does something
// (toggle rows flip their switch, choice rows pick); rows that just hold a button group
// or a status chip show no hover and no pointing hand.
ListRow {
    id: row
    property alias title: t.text
    property alias detail: d.text
    property alias detailColor: d.color
    property alias trailing: trail.data
    property string alertText: ""
    signal alertLink(string link)
    interactive: false
    property string iconName: ""      // a leading icon
    width: parent ? parent.width : 0
    // Compact windows: a control that would crowd the text drops under it, left-aligned.
    readonly property bool stacked: Ui.compact && trail.width > (width - Style.spacingL * 2) * 0.4
    // M3 list items: one line 56, two lines 72, taller only when the text wraps or a control (a text field)
    // needs the room, so a field's row is as tall as its neighbours with a supporting line.
    height: stacked ? texts.implicitHeight + trail.height + Style.spacingM * 2 + Style.spacingS
                    : Math.max(d.visible ? 72 : 56, texts.implicitHeight + Style.spacingM * 2, trail.height + Style.spacingM * 2)
    DIcon { id: lead; size: Style.iconSize; visible: iconName !== ""; name: iconName; anchors.verticalCenter: texts.verticalCenter; color: selected ? Theme.onSecondaryContainer : Theme.onSurfaceVariant }
    Column {
        id: texts
        x: lead.visible ? lead.width + Style.spacingL : 0
        width: stacked ? parent.width - x : parent.width - x - (trail.width > 0 ? trail.width + Style.spacingL : 0)
        y: stacked ? Style.spacingM : (parent.height - height) / 2
        LineText { id: t; width: parent.width; font.pixelSize: Style.fontSizeLarge; wrapMode: Text.WordWrap; elide: Text.ElideNone }
        LineText { id: d; width: parent.width; visible: text !== ""; color: Theme.onSurfaceVariant; wrapMode: Text.WordWrap; elide: Text.ElideNone }
        LineText { width: parent.width; visible: text !== ""; text: alertText; textFormat: Text.StyledText; color: Theme.error; linkColor: Theme.error; wrapMode: Text.WordWrap; elide: Text.ElideNone; onLinkActivated: l => alertLink(l) }
    }
    Row {
        id: trail
        x: stacked ? 0 : parent.width - width
        y: stacked ? texts.y + texts.height + Style.spacingS : (parent.height - height) / 2
        spacing: Style.spacingS
        // Every control sits on the row's centre line, a button as much as a field.
        function centre() {
            for (let i = 0; i < children.length; i++) {
                const c = children[i];
                if (c && c.anchors !== undefined && c.visible !== undefined)
                    c.anchors.verticalCenter = trail.verticalCenter;
            }
        }
        onChildrenChanged: centre()
    }
}
