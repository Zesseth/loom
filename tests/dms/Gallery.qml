import QtQuick
import qs.DCommon.Common
import qs.DCommon.Widgets
import qs.DCommon.Settings

Rectangle {
    width: 900
    height: 700
    color: Style.hostSurface

    function openMenu() {
        dropdown.showDropdownMenu();
        return dropdown.menuVisible;
    }

    Column {
        anchors.fill: parent
        anchors.margins: Style.spacingXL
        spacing: Style.spacingL

        Row {
            spacing: Style.spacingM
            DButton { text: "Play now"; iconName: "play_arrow" }
            DButton { text: "Shuffle"; iconName: "shuffle"; variant: "tonal" }
            DButton { text: "Cancel"; variant: "text" }
            DIconButton { iconName: "favorite"; variant: "tonal" }
            DSplitButton { text: "Play"; iconName: "play_arrow" }
            DFab { iconName: "search" }
        }
        DButtonGroup { model: ["Queue", "Lyrics", "Credits"]; currentIndex: 1 }
        DFilterChips { width: parent.width; model: ["Albums", "Artists", "Tracks"] }
        Row {
            spacing: Style.spacingM
            DTextField { width: 280; placeholderText: "Search" }
            DToggle { checked: true }
            DCircularWavyProgress { }
        }
        DSlider { width: 400; value: 40; startIcon: "volume_up" }
        M3WaveProgress { width: 400; height: 24; value: 0.5; isPlaying: true }
        DDropdown { id: dropdown; width: 500; text: "Theme"; options: ["Light", "Dark", "Follow DMS"]; currentValue: "Light" }
        SettingsCard {
            width: 600
            SettingsToggleRow { text: "Show signal path"; checked: true }
        }
    }
}
