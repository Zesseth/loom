import QtQuick
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

// Roon's message hero (component_message_hero, messages.broo:70-110): the first Core message with a
// `hero` template, as a card over a dimmed window. Shown once: messageSeen when it appears; the
// action link opens the template's URL (messageEngaged, then dismissed like Roon); the X dismisses.
Popup {
    id: root
    readonly property var msg: Roon.coreMessages.hero || ({})
    readonly property var h: msg.hero || ({})
    property string shownOid: ""
    property var dismissed: ({})
    readonly property bool wanted: !!msg.oid && !dismissed[String(msg.oid)] && Roon.internalLink === "connected"
    onWantedChanged: if (wanted) open(); else close()
    Component.onCompleted: if (wanted) open()
    onOpened: {
        if (shownOid !== String(msg.oid)) {
            shownOid = String(msg.oid);
            Roon.muse("messageSeen", { oid: shownOid });
        }
    }
    function dismiss() {
        const d = Object.assign({}, dismissed);
        d[String(msg.oid)] = true;
        dismissed = d;
        Roon.muse("messageDismiss", { oid: String(msg.oid) });
        close();
    }

    modal: true
    dim: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    parent: Overlay.overlay
    anchors.centerIn: Overlay.overlay
    width: Math.min(560, parent ? parent.width - Style.spacingXL * 2 : 560)
    padding: (Style.spacingXL + Style.spacingS)
    background: Rectangle { color: Theme.surfaceContainerHigh; radius: Style.cornerRadiusXL }
    Overlay.modal: Rectangle { color: Theme.withAlpha(Theme.scrim, 0.5) }
    onClosed: if (wanted) dismiss()

    contentItem: Column {
        spacing: Style.spacingL
        Item {
            width: parent.width
            height: closeBtn.height
            LoomIconButton { id: closeBtn; anchors.right: parent.right; iconName: "close"; tooltipText: "Close"; onClicked: root.dismiss() }
        }
        LineText {
            width: parent.width
            text: root.h.title || ""
            font.family: Ui.displayFamily(text)
            font.weight: Ui.displayWeight(text)
            font.pixelSize: Ui.compact ? Style.fontSizeXXLarge : Style.fontSizeDisplay
            renderType: Text.QtRendering
            wrapMode: Text.WordWrap
            elide: Text.ElideNone
        }
        LineText { width: parent.width; text: root.h.body || ""; color: Theme.onSurfaceVariant; font.pixelSize: Style.fontSizeLarge; wrapMode: Text.WordWrap; elide: Text.ElideNone }
        LoomButton {
            visible: !!root.h.actionLabel
            variant: "filled"
            text: root.h.actionLabel || ""
            onClicked: {
                Roon.muse("messageEngaged", { oid: String(root.msg.oid) });
                if (root.h.actionUrl) Ui.openExternal(root.h.actionUrl);
                root.dismiss();
            }
        }
    }
}
