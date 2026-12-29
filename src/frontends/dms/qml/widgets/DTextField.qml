import QtQuick
import qs.DCommon.Widgets
import Loom
import qs.DCommon.Common

// A filled text field (M3 filled, corner XS, 48 high), the one the DMS dialogs use.
// `text` is the current value; accepted() on Enter, edited() while typing.
// `toolbar`: the field in a row of buttons (a page's filter): the buttons' height and full corners, a search icon.
Rectangle {
    id: root
    property alias text: input.text
    property string placeholder
    property string label
    property bool password: false
    property bool error: false
    property alias inputItem: input
    property alias validator: input.validator
    property alias inputMethodHints: input.inputMethodHints
    property int horizontalAlignment: TextInput.AlignLeft
    property bool toolbar: false
    property real toolbarHeight: Style.buttonHeightS   // the row's button height
    signal accepted
    signal edited

    function focusAndSelect() { input.forceActiveFocus(); input.selectAll(); }

    implicitWidth: 240
    implicitHeight: toolbar ? toolbarHeight : 48
    radius: toolbar ? height / 2 : Style.cornerRadiusXS
    color: Theme.surfaceContainerHighest
    border.width: input.activeFocus || root.error ? 2 : 0
    border.color: root.error ? Theme.error : Theme.primary
    Accessible.role: Accessible.EditableText
    Accessible.name: label || placeholder

    LineText {
        visible: root.label !== "" && input.text === ""
        anchors.fill: input
        text: root.label || root.placeholder
        color: Theme.onSurfaceVariant
        font.pixelSize: Style.fontSizeLarge
    }
    LineText {
        visible: root.label === "" && root.placeholder !== "" && input.text === ""
        anchors.fill: input
        text: root.placeholder
        color: Theme.withAlpha(Theme.onSurfaceVariant, 0.7)
        font.pixelSize: root.toolbar ? Style.fontSizeMedium : Style.fontSizeLarge
    }
    DIcon {
        id: searchIcon
        visible: root.toolbar
        x: Style.spacingM
        anchors.verticalCenter: parent.verticalCenter
        name: "search"
        size: root.toolbarHeight < Style.buttonHeightS ? Style.iconSizeSmall : Style.iconSize
        color: Theme.onSurfaceVariant
    }
    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: root.toolbar ? Style.spacingM + searchIcon.size + Style.spacingS : Style.spacingL
        anchors.rightMargin: Style.spacingL
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: root.horizontalAlignment
        echoMode: root.password ? TextInput.Password : TextInput.Normal
        font.family: Theme.fontFamily
        font.pixelSize: root.toolbar ? Style.fontSizeMedium : Style.fontSizeLarge
        color: Theme.onSurface
        clip: true
        selectByMouse: true
        selectionColor: Theme.withAlpha(Theme.primary, 0.3)
        selectedTextColor: Theme.onSurface
        onAccepted: root.accepted()
        onTextEdited: root.edited()
    }
}
