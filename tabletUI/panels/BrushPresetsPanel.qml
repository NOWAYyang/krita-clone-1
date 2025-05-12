/* Krita - BrushPresetsPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

PopUpPanel {
    id: brushPresetsPanel
    anchors.top: topBar.bottom
    anchors.bottom: parent.bottom
    title: qsTr("Brush Presets")
    sourceComponent: brushPresetsPanelComponent

    onClosed: {
        canvasScreen.closeOpenedPanel();
    }

    Component {
        id: brushPresetsPanelComponent
        Item {
            TabIconBar {
                id: brushPresetsTabs
                width: parent.width
                tabIconList: [SharedProps.selectedBrushPreset,
                "../images/layerbox/" + SharedProps.themePrefix + "properties.svg"]
            }
            TabPanelContainer {
                id: brushPresetsPanels
                width: parent.width
                anchors.top: brushPresetsTabs.bottom
                anchors.bottom: parent.bottom
                anchors.topMargin: SharedProps.margins
                currentIndex: brushPresetsTabs.currentIndex

                Item {
                    id: presetSelector
                    anchors.fill: parent
                    // TODO
                    DefaultLabel {
                        width: parent.width
                        anchors.centerIn: parent
                        text: "Here will be brush preset selector."
                    }

                    // Flickable {
                    //     id: brushPresetList
                    //     anchors.fill: parent
                    //     contentWidth: brushPresetsFlow.width
                    //     contentHeight: brushPresetsFlow.height
                    //     clip: true
                    //     flickableDirection: Flickable.VerticalFlick
                    //
                    //     Flow {
                    //         id: brushPresetsFlow
                    //         width: brushPresetsPanels.width
                    //         height: childrenRect.height
                    //         Repeater {
                    //             id: brushPresetsRepeater
                    //             model: []
                    //             delegate: Item {
                    //             }
                    //         }
                    //     }
                    // }
                }

                Item {
                    id: presetSettings
                    anchors.fill: parent
                    // TODO
                    DefaultLabel {
                        width: parent.width
                        anchors.centerIn: parent
                        text: "Here will be brush preset editor."
                    }
                }
            }
        }
    }
}
