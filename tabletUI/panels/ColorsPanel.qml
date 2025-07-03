/* Krita - ColorsPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"
import "../colorTabs"

PopUpPanel {
    id: colorsPanel
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    title: panelItem.tabsContent.children[panelItem.tabsContent.currentIndex].title // qmllint disable missing-property
    sourceComponent: colorsPanelComponent

    Component {
        id: colorsPanelComponent
        Item {
            property alias tabsContent: tabsContent

            TabIconBar {
                id: colorPanelTabs
                width: parent.width
                tabIconList: [
                    "../images/newIcons/" + SharedProps.themePrefix + "colorSelector.svg",
                    "../images/newIcons/" + SharedProps.themePrefix + "colorSelectorSpecific.svg",
                    "../images/newIcons/" + SharedProps.themePrefix + "colorPalette.svg",
                    "../images/newIcons/" + SharedProps.themePrefix + "history.svg"
                ]
            }

            TabPanelContainer {
                id: tabsContent
                width: parent.width
                anchors.top: colorPanelTabs.bottom
                anchors.bottom: parent.bottom
                anchors.topMargin: SharedProps.margins
                currentIndex: colorPanelTabs.currentIndex

                ColorSelector {
                    id: mainColorSelector
                }

                SpecificColorSelector {
                    id: specificColorSelector
                }

                ColorPalette {
                    id: colorPalette
                    colorsPanel: colorsPanel
                }

                ColorHistory {
                    id: colorHistory
                }
            }
        }
    }
}
