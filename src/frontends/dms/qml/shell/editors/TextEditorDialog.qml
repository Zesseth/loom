import QtQuick
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

// Roon's dialog_texteditor: a titled multi-line input, "Save" (returns the text when it changed) and "Cancel", which asks
// before throwing away changes (texteditor_confirm_discard).
LoomDialog {
    id: root
    property string original: ""
    signal saved(string text)
    dialogWidth: 600
    closePolicy: Popup.NoAutoClose
    function begin(title, text) { heading = title; original = text || ""; area.text = original; open(); area.forceActiveFocus(); }
    function cancel() { if (area.text !== original) discard.open(); else close(); }
    Rectangle {
        width: parent.width
        height: 260
        radius: Style.cornerRadiusXS
        color: Theme.surfaceContainerHighest
        border.width: area.activeFocus ? 2 : 0
        border.color: Theme.primary
        Flickable {
            id: fl
            anchors.fill: parent
            anchors.margins: Style.spacingM
            contentHeight: area.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            TextEdit { id: area; width: fl.width; wrapMode: TextEdit.Wrap; font.family: Theme.fontFamily; font.pixelSize: Style.fontSizeMedium; color: Theme.onSurface; selectByMouse: true }
        }
    }
    buttons: [
        LoomButton { variant: "text"; text: "Cancel"; onClicked: root.cancel() },
        LoomButton { variant: "filled"; text: "Save"; onClicked: { root.close(); if (area.text !== root.original) root.saved(area.text); } }
    ]
    ConfirmDialog { id: discard; heading: "Discard changes?"; message: "Are you sure you want to leave without saving your changes?"; confirmText: "Yes"; cancelText: "No"; onConfirmed: root.close() }
}
