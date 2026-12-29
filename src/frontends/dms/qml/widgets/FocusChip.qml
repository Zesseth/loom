import QtQuick
import qs.DCommon.Widgets
import Loom
import qs.DCommon.Common

// An applied Focus value, as Roon shows it next to the heart: "+ 25 Most played ✕".
// The sign toggles between keeping (+) and leaving out (−) those albums; ✕ removes it.
// Same height and pill shape as the toolbar's DButtons.
Rectangle {
    id: root
    property string text
    property bool exclude: false
    property bool canExclude: true
    signal toggled
    signal removed

    implicitHeight: Style.buttonHeightXS
    implicitWidth: row.implicitWidth + Style.spacingXS * 2
    radius: height / 2
    color: root.exclude ? Theme.errorContainer : Theme.secondaryContainer
    readonly property color contentColor: root.exclude ? Theme.onErrorContainer : Theme.onSecondaryContainer

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: Style.spacingXS
        spacing: Style.spacingXS
        Rectangle {
            id: sign
            width: 24; height: 24
            radius: 12
            anchors.verticalCenter: parent.verticalCenter
            color: signMouse.containsMouse && root.canExclude ? Theme.withAlpha(root.contentColor, Style.stateLayerHover) : "transparent"
            DIcon { anchors.centerIn: parent; name: root.exclude ? "remove" : "add"; size: Style.iconSizeSmall; color: root.contentColor }
            MouseArea {
                id: signMouse
                anchors.fill: parent
                enabled: root.canExclude
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggled()
            }
        }
        LineText {
            text: root.text
            anchors.verticalCenter: parent.verticalCenter
            color: root.contentColor
            font.weight: Style.fontWeightMedium
        }
        Rectangle {
            width: 24; height: 24
            radius: 12
            anchors.verticalCenter: parent.verticalCenter
            color: closeMouse.containsMouse ? Theme.withAlpha(root.contentColor, Style.stateLayerHover) : "transparent"
            DIcon { anchors.centerIn: parent; name: "close"; size: Style.iconSizeSmall; color: root.contentColor }
            MouseArea {
                id: closeMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.removed()
            }
        }
    }
}
