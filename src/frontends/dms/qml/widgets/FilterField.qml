import QtQuick
import Loom
import qs.DCommon.Common
import qs.DCommon.Widgets

// Roon's "Filter" button that becomes a search field: the text goes out 300 ms after typing
// stops; Escape clears it and closes the field.
Row {
    id: root
    property bool open: false
    property string text: ""
    signal changed(string text)
    spacing: Style.spacingXS

    function close() {
        delay.stop();
        input.text = "";
        open = false;
        if (text !== "")
            changed("");
    }

    DSearchField {
        id: input
        visible: root.open
        width: 220
        fieldHeight: Style.buttonHeightXS
        topPadding: 0
        bottomPadding: 0
        leftIconSize: Style.iconSizeSmall
        placeholderText: "Filter"
        text: root.text
        anchors.verticalCenter: parent.verticalCenter
        onTextEdited: if (root.open && text !== root.text) delay.restart()
        Keys.onEscapePressed: root.close()
        Timer { id: delay; interval: 300; onTriggered: root.changed(input.text) }
    }
    LoomButton {
        variant: root.open ? "filled" : "tonal"
        text: "Filter"
        iconName: "search"
        buttonHeight: Style.buttonHeightXS
        anchors.verticalCenter: parent.verticalCenter
        onClicked: {
            if (root.open) {
                root.close();
            } else {
                root.open = true;
                input.forceActiveFocus();
            }
        }
    }
}
