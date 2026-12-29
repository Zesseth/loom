import QtQuick
import Loom
import qs.DCommon.Common

// Roon's "Manage presets": the list of presets with Rename and delete on each; Rename takes a
// new name, delete asks first. Used for MUSE presets and for saved EQs.
LoomDialog {
    id: root
    property var presets: []
    property string emptyText: "You don't have any presets"
    property string renameHeading: "Rename preset"
    property string renameLabel: "New preset name"
    property bool canLoad: false
    signal loadPreset(string oid)
    signal rename(string oid, string name)
    signal remove(string oid)
    property string target
    property string targetName

    dialogWidth: 460
    bodySpacing: 2
    LineText {
        visible: root.presets.length === 0
        width: parent.width
        text: root.emptyText
        color: Theme.onSurfaceVariant
        wrapMode: Text.WordWrap
        elide: Text.ElideNone
    }
    Repeater {
        model: root.presets
        delegate: ListRow {
            id: row
            required property var modelData
            required property int index
            width: root.width - Style.spacingXL * 2
            height: 56
            first: index === 0
            last: index === root.presets.length - 1
            restColor: Theme.surfaceContainerLow
            interactive: root.canLoad
            onClicked: { root.close(); root.loadPreset(row.modelData.oid); }
            LineText {
                anchors.left: parent.left
                anchors.right: actions.left
                anchors.rightMargin: Style.spacingS
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.name
                font.pixelSize: Style.fontSizeLarge
            }
            Row {
                id: actions
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                LoomButton {
                    variant: "text"
                    text: "Rename"
                    buttonHeight: Style.buttonHeightXS
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: { root.target = row.modelData.oid; root.targetName = row.modelData.name; rename.ask(row.modelData.name); }
                }
                LoomIconButton {
                    iconName: "delete"
                    tooltipText: "Delete"
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: { root.target = row.modelData.oid; root.targetName = row.modelData.name; confirm.open(); }
                }
            }
        }
    }
    buttons: [ LoomButton { variant: "text"; text: "Done"; onClicked: root.close() } ]

    TextPrompt {
        id: rename
        heading: root.renameHeading
        label: root.renameLabel
        emptyError: "Enter a name for your preset"
        onAccepted: text => root.rename(root.target, text)
    }
    ConfirmDialog {
        id: confirm
        heading: "Delete preset?"
        message: "Are you sure you want to delete this preset? This can't be undone."
        confirmText: "Delete"
        onConfirmed: root.remove(root.target)
    }
}
