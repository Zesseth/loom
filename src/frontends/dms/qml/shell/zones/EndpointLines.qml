import QtQuick
import Loom
import qs.DCommon.Common

// One endpoint (zone output) as Roon lists it in the zone picker, the grouping and transfer dialogs:
// its name ("Unnamed" when it has none; with `renamable` an unnamed one is a field, Enter names it:
// outputRename), the private badge, the not-available marker, and the device line under it
// (zones[].outputs[].device: the device name, a Squeezebox model, Meridian "<model>#<serial>").
Column {
    id: root
    property var output: ({})
    property bool renamable: false
    property color nameColor: Theme.onSurface
    property color lineColor: Theme.onSurfaceVariant
    property bool bold: false
    readonly property string epName: output.endpointName !== undefined ? output.endpointName : (output.name || "")
    spacing: 0
    Row {
        spacing: Style.spacingXS
        width: parent.width
        LineText {
            visible: !(root.renamable && root.epName === "")
            width: Math.min(implicitWidth, root.width - badges.width - Style.spacingXS)
            text: root.epName !== "" ? root.epName : "Unnamed"
            color: root.nameColor
            font.weight: root.bold ? Style.fontWeightMedium : Theme.fontWeight
            anchors.verticalCenter: parent.verticalCenter
        }
        Rectangle {
            visible: root.renamable && root.epName === ""
            width: Math.min(220, root.width - badges.width - Style.spacingXS)
            height: 28
            radius: Style.cornerRadiusXS
            color: Theme.surfaceContainerHighest
            border.width: field.activeFocus ? 2 : 0
            border.color: Theme.primary
            anchors.verticalCenter: parent.verticalCenter
            TextInput {
                id: field
                anchors.fill: parent
                anchors.leftMargin: Style.spacingS
                anchors.rightMargin: Style.spacingS
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                font.family: Theme.fontFamily
                font.pixelSize: Style.fontSizeMedium
                color: Theme.onSurface
                onAccepted: { if (text.trim() !== "") Roon.muse("outputRename", { output: root.output.id, name: text.trim() }); focus = false; }
                LineText { visible: field.text === ""; anchors.verticalCenter: parent.verticalCenter; text: "Unnamed"; color: Theme.onSurfaceVariant }
            }
        }
        Row {
            id: badges
            spacing: Style.spacingXS
            anchors.verticalCenter: parent.verticalCenter
            TipIcon { visible: !!root.output.isPrivate; name: "lock"; tip: "Private audio output" }
            TipIcon { visible: root.output.available === false; name: "error"; color: Theme.error; tip: "Zone is not available" }
        }
    }
    LineText {
        visible: text !== ""
        width: parent.width
        text: root.output.device || ""
        color: root.lineColor
        font.pixelSize: Style.fontSizeSmall
    }
}
