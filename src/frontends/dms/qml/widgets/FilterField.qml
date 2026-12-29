import QtQuick
import Loom
import qs.DCommon.Common

// Roon's "Filter" button that becomes a search field: the text goes out 300 ms after typing
// stops; Escape clears it and closes the field.
Row {
    id: root
    property bool open: false
    property string text: ""
    signal changed(string text)
    spacing: Style.spacingXS
    Rectangle {
        visible: root.open
        width: 220
        height: Style.buttonHeightXS
        radius: height / 2
        color: Theme.surfaceContainerHighest
        anchors.verticalCenter: parent.verticalCenter
        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: Style.spacingM
            anchors.rightMargin: Style.spacingM
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.fontFamily
            font.pixelSize: Style.fontSizeMedium
            color: Theme.onSurface
            clip: true
            text: root.text
            onTextEdited: delay.restart()
            Keys.onEscapePressed: { text = ""; root.open = false; root.changed(""); }
        }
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
                input.text = "";
                root.open = false;
                if (root.text !== "")
                    root.changed("");
            } else {
                root.open = true;
                input.forceActiveFocus();
            }
        }
    }
}
