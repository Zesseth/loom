import QtQuick
import QtQuick.Controls.Basic
import Loom
import qs.DCommon.Common

// Roon's sort dropdowns ("Recordings by popularity ▾"): titled groups of choices (VIEW, SORT BY)
// and toggles under a divider ("Only complete recordings"), as an M3E menu. The chosen option is
// in primary with an arrow for its direction; choosing it again flips the direction.
// sections: [{ title, options: [{ text, value, selected, ascending }] }]; toggles: [{ text, value, checked }].
Popup {
    id: root
    focus: true
    property var sections: []
    property var toggles: []
    signal chosen(string section, string value)
    signal toggled(string value)

    padding: Style.spacingXS
    margins: Style.spacingS
    implicitWidth: 288
    background: Rectangle {
        color: Theme.surfaceContainerLow
        radius: Style.cornerRadiusL
        border.width: 1
        border.color: Theme.withAlpha(Theme.outlineVariant, 0.5)
    }
    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Style.expressiveDurations.expressiveFastEffects; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.expressiveCurves.expressiveFastEffects }
    }
    exit: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Style.expressiveDurations.expressiveFastEffects } }

    component Choice: Rectangle {
        id: choice
        property string text
        property bool selected: false
        property string trailingIcon: ""
        property bool check: false
        property bool checked: false
        signal clicked
        width: parent ? parent.width : 0
        height: 40
        radius: Style.cornerRadiusXS
        color: selected ? Theme.secondaryContainer : "transparent"
        StateLayer { radius: choice.radius; stateColor: choice.selected ? Theme.onSecondaryContainer : Theme.onSurface; hovered: area.containsMouse; pressed: area.pressed }
        LineText {
            anchors.left: parent.left
            anchors.leftMargin: Style.spacingM
            anchors.right: tail.left
            anchors.rightMargin: Style.spacingS
            anchors.verticalCenter: parent.verticalCenter
            text: choice.text
            color: choice.selected ? Theme.onSecondaryContainer : Theme.onSurface
            font.weight: choice.selected ? Style.fontWeightMedium : Theme.fontWeight
        }
        Item {
            id: tail
            anchors.right: parent.right
            anchors.rightMargin: Style.spacingM
            anchors.verticalCenter: parent.verticalCenter
            width: choice.check ? toggle.width : 20
            height: 20
            DIcon { anchors.centerIn: parent; visible: choice.trailingIcon !== ""; name: choice.trailingIcon; size: Style.iconSizeMedium; color: Theme.onSecondaryContainer }
            DToggle { id: toggle; anchors.centerIn: parent; visible: choice.check; checked: choice.checked; enabled: false }
        }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: choice.clicked() }
    }

    contentItem: Column {
        Keys.onTabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        Keys.onBacktabPressed: ev => { const w = Window.window; if (w && w.activeFocusItem) w.activeFocusItem.nextItemInFocusChain(false).forceActiveFocus(Qt.TabFocusReason); ev.accepted = true; }
        id: column
        spacing: 2
        Repeater {
            model: root.sections
            delegate: Column {
                id: sec
                required property var modelData
                required property int index
                width: column.width
                spacing: 2
                LineText {
                    x: Style.spacingM
                    height: 32
                    verticalAlignment: Text.AlignVCenter
                    text: sec.modelData.title
                    font.pixelSize: Style.fontSizeSmall
                    font.weight: Style.fontWeightMedium
                    font.letterSpacing: 0.5
                    color: Theme.onSurfaceVariant
                }
                Repeater {
                    model: sec.modelData.options
                    delegate: Choice {
                        required property var modelData
                        text: modelData.text
                        selected: !!modelData.selected
                        trailingIcon: modelData.selected && modelData.ascending !== undefined
                                      ? (modelData.ascending ? "arrow_upward" : "arrow_downward") : (modelData.selected ? "check" : "")
                        onClicked: { root.close(); root.chosen(sec.modelData.id || sec.modelData.title, modelData.value); }
                    }
                }
            }
        }
        Rectangle { visible: root.toggles.length > 0; width: column.width; height: 9; color: "transparent"
            Rectangle { anchors.centerIn: parent; width: parent.width - Style.spacingS * 2; height: 1; color: Theme.outlineVariant } }
        Repeater {
            model: root.toggles
            delegate: Choice {
                required property var modelData
                text: modelData.text
                check: true
                checked: !!modelData.checked
                onClicked: { root.close(); root.toggled(modelData.value); }
            }
        }
    }
}
