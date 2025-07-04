/* Krita - PaletteSelectorPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"
import "../colorTabs/paletteComponents"

PopUpPanel {
    id: paletteSelectorPanel
    title: qsTr("Palette Selector")
    sourceComponent: tagsManagerPanelComponent
    visible: true
    isChildPanel: true

    required property PaletteObject selectedPalette
    // required property string resourceName
    // required property list<string> resourceTags

    Component {
        id: tagsManagerPanelComponent

        Item {

            ResourceSelector {
                id: presetSelector

                resourceItemComponent: PaletteSelectionButton {}
                parentPanel: paletteSelectorPanel
                searchFieldTitle: qsTr("Search Color Palette")
                tipsText: qsTr("Tips: Long Press on a color palette to set its tags.")
                tagList: ["All", "Default Palettes", "My Palettes"]
                resourceArray: SharedProps.paletteList
            }
        }
    }
}
