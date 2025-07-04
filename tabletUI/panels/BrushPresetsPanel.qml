/* Krita - BrushPresetsPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: brushPresetsPanel
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    title: qsTr("Brush Presets")
    sourceComponent: brushPresetsPanelComponent

    Component {
        id: brushPresetsPanelComponent
        Item {
            TabIconBar {
                id: brushPresetsTabs
                width: parent.width
                tabIconList: [
                    SharedProps.selectedBrushPresetName ? "../images/presetIcons/" + SharedProps.selectedBrushPresetName + ".kpp" : "",
                    "../images/layerbox/" + SharedProps.themePrefix + "properties.svg"
                ]
            }
            TabPanelContainer {
                id: brushPresetsPanels
                width: parent.width
                anchors.top: brushPresetsTabs.bottom
                anchors.bottom: parent.bottom
                anchors.topMargin: SharedProps.margins
                currentIndex: brushPresetsTabs.currentIndex

                ResourceSelector {
                    id: presetSelector

                    resourceItemComponent: BrushPresetButton {
                        width: parent ?
                            Math.floor(parent.width / Math.floor(parent.width / (1.5 * SharedProps.buttonSize))) : 0
                    }
                    parentPanel: brushPresetsPanel
                    searchFieldTitle: qsTr("Search Brush Preset")
                    tipsText: qsTr("Tips: Long Press on a brush preset to set its tags.")
                    tagList: ["All", "Eraser", "Ink", "Paint", "Sketch", "Blend"]
                    resourceArray: [
                        {
                            "uid": "1", // fake uid for test
                            "name": "a)_Eraser_Circle",
                            "iconSource": "../images/presetIcons/a)_Eraser_Circle.kpp",
                            "tags": ["Eraser"],
                            "dirty": true // test dirty-preset icon
                        },
                        {
                            "uid": "2",
                            "name": "a)_Eraser_Small",
                            "iconSource": "../images/presetIcons/a)_Eraser_Small.kpp",
                            "tags": ["Eraser"],
                            "dirty": false
                        },
                        {
                            "uid": "3",
                            "name": "a)_Eraser_Soft",
                            "iconSource": "../images/presetIcons/a)_Eraser_Soft.kpp",
                            "tags": ["Eraser"],
                            "dirty": false
                        },
                        {
                            "uid": "4",
                            "name": "d)_Ink-2_Fineliner",
                            "iconSource": "../images/presetIcons/d)_Ink-2_Fineliner.kpp",
                            "tags": ["Ink"],
                            "dirty": false
                        },
                        {
                            "uid": "5",
                            "name": "d)_Ink-3_Gpen",
                            "iconSource": "../images/presetIcons/d)_Ink-3_Gpen.kpp",
                            "tags": ["Ink"],
                            "dirty": false
                        },
                        {
                            "uid": "6",
                            "name": "d)_Ink-4_Pen_Rough",
                            "iconSource": "../images/presetIcons/d)_Ink-4_Pen_Rough.kpp",
                            "tags": ["Ink"],
                            "dirty": false
                        },
                        {
                            "uid": "7",
                            "name": "b)_Airbrush_Soft",
                            "iconSource": "../images/presetIcons/b)_Airbrush_Soft.kpp",
                            "tags": ["Paint"],
                            "dirty": false
                        },
                        {
                            "uid": "8",
                            "name": "b)_Basic-3_Flow",
                            "iconSource": "../images/presetIcons/b)_Basic-3_Flow.kpp",
                            "tags": ["Paint"],
                            "dirty": false
                        },
                        {
                            "uid": "9",
                            "name": "b)_Basic-4_Flow_Opacity",
                            "iconSource": "../images/presetIcons/b)_Basic-4_Flow_Opacity.kpp",
                            "tags": ["Paint"],
                            "dirty": false
                        },
                        {
                            "uid": "10",
                            "name": "b)_Basic-5_Size_default",
                            "iconSource": "../images/presetIcons/b)_Basic-5_Size_default.kpp",
                            "tags": ["Paint"],
                            "dirty": false
                        },
                        {
                            "uid": "11",
                            "name": "b)_Basic-5_Size_Opacity",
                            "iconSource": "../images/presetIcons/b)_Basic-5_Size_Opacity.kpp",
                            "tags": ["Paint"],
                            "dirty": false
                        },
                        {
                            "uid": "12",
                            "name": "b)_Basic-6_Details",
                            "iconSource": "../images/presetIcons/b)_Basic-6_Details.kpp",
                            "tags": ["Paint"],
                            "dirty": false
                        },
                        {
                            "uid": "13",
                            "name": "c)_Pencil-1_Hard",
                            "iconSource": "../images/presetIcons/c)_Pencil-1_Hard.kpp",
                            "tags": ["Sketch"],
                            "dirty": false
                        },
                        {
                            "uid": "14",
                            "name": "c)_Pencil-2",
                            "iconSource": "../images/presetIcons/c)_Pencil-2.kpp",
                            "tags": ["Sketch"],
                            "dirty": false
                        },
                        {
                            "uid": "15",
                            "name": "c)_Pencil-3_Large_4B",
                            "iconSource": "../images/presetIcons/c)_Pencil-3_Large_4B.kpp",
                            "tags": ["Sketch"],
                            "dirty": false
                        },
                        {
                            "uid": "16",
                            "name": "k)_Blender_Basic",
                            "iconSource": "../images/presetIcons/k)_Blender_Basic.kpp",
                            "tags": ["Blend"],
                            "dirty": false
                        },
                        {
                            "uid": "17",
                            "name": "k)_Blender_Blur",
                            "iconSource": "../images/presetIcons/k)_Blender_Blur.kpp",
                            "tags": ["Blend"],
                            "dirty": false
                        },
                        {
                            "uid": "18",
                            "name": "k)_Blender_Knife_Edge",
                            "iconSource": "../images/presetIcons/k)_Blender_Knife_Edge.kpp",
                            "tags": ["Blend"],
                            "dirty": false
                        },
                        {
                            "uid": "19",
                            "name": "k)_Blender_Pixelize",
                            "iconSource": "../images/presetIcons/k)_Blender_Pixelize.kpp",
                            "tags": ["Blend"],
                            "dirty": false
                        },
                        {
                            "uid": "20",
                            "name": "k)_Blender_Rake",
                            "iconSource": "../images/presetIcons/k)_Blender_Rake.kpp",
                            "tags": ["Blend"],
                            "dirty": false
                        }
                    ]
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
