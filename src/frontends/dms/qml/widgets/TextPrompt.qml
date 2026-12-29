import QtQuick
import Loom
import qs.DCommon.Common

// Ask for one line of text (a preset name, a folder name, a URL): heading, optional message,
// a field, Cancel and a confirm button. An empty answer shows `emptyError` and stays open.
DDialog {
    id: root
    property string message
    property string label
    property string confirmText: "Save"
    property string emptyError
    property string errorText
    property bool allowEmpty: false
    signal accepted(string text)

    function ask(initial) {
        errorText = "";
        field.text = initial || "";
        open();
        field.focusAndSelect();
    }
    function submit() {
        const t = field.text.trim();
        if (t === "" && !allowEmpty) {
            errorText = emptyError || "";
            return;
        }
        close();
        accepted(t);
    }
    onOpened: field.focusAndSelect()

    LineText {
        visible: root.message !== ""
        width: parent.width
        text: root.message
        color: Theme.onSurfaceVariant
        wrapMode: Text.WordWrap
        elide: Text.ElideNone
    }
    DTextField {
        id: field
        width: parent.width
        label: root.label
        error: root.errorText !== ""
        onAccepted: root.submit()
        onEdited: root.errorText = ""
    }
    LineText {
        visible: root.errorText !== ""
        width: parent.width
        text: root.errorText
        color: Theme.error
        font.pixelSize: Style.fontSizeSmall
    }
    buttons: [
        LoomButton { variant: "text"; text: "Cancel"; onClicked: root.close() },
        LoomButton { variant: "filled"; text: root.confirmText; onClicked: root.submit() }
    ]
}
