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

    property string selectedTag: ""
    property string searchFilter: ""

    onSelectedTagChanged: {
        refreshPresetList();
    }

    onSearchFilterChanged: {
        refreshPresetList();
    }

    Component.onCompleted: {
        selectedTag = "All";
    }

    function refreshPresetList() {
        presetList.filterPresets(selectedTag, searchFilter);
    }

    Component {
        id: brushPresetsPanelComponent
        Item {
            TabIconBar {
                id: brushPresetsTabs
                width: parent.width
                tabIconList: [
                    SharedProps.selectedBrushPresetName ? "../images/presetIcons/" + SharedProps.selectedBrushPresetName : "",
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

                Item {
                    id: presetSelector
                    anchors.fill: parent
                    Row {
                        id: topRow
                        z: 100
                        spacing: SharedProps.smallMargins
                        width: parent.width
                        SimpleComboBox {
                            id: tagSelector
                            width: parent.width - 3 * (SharedProps.buttonSize + SharedProps.smallMargins)
                            menuContent: brushPresetsPanel.tagList
                            currentIndex: 0

                            onTextChanged: {
                                brushPresetsPanel.selectedTag = text;
                            }
                        }
                        SimpleButton {
                            id: searchButton
                            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "search.svg"
                            onClicked: {
                                // qmllint disable unqualified
                                mobileTextField.open(qsTr("Search Brush Preset"), searchFilter.text, qsTr("Search"), "", searchPresetList, searchFilter)
                                // qmllint enable unqualified
                            }
                        }
                        SimpleButton {
                            id: createTagButton
                            icon.source: "../images/copies/" + SharedProps.themePrefix + "bookmarks.svg"
                            onClicked: {
                                brushPresetsPanel.childPanelSource = "../panels/TagsManagerPanel.qml"
                            }
                        }
                        SimpleButton {
                            id: manageBundlesButton
                            icon.source: "../images/copies/" + SharedProps.themePrefix + "bundle_archive.svg"
                            onClicked: {
                                brushPresetsPanel.childPanelSource = "../panels/BundlesManagerPanel.qml"
                            }
                        }
                    }

                    Item {
                        id: searchArea
                        anchors.top: topRow.bottom
                        anchors.topMargin: SharedProps.margins
                        width: parent.width
                        height: visible ? SharedProps.buttonSize : 0
                        visible: searchFilter.text != ""

                        Rectangle {
                            anchors {
                                top: parent.top
                                bottom: parent.bottom
                                left: parent.left
                                right: closeSearchButton.left
                            }
                            color: searchAreaClick.pressed ? SharedProps.selectedPalette.accent :
                                                            SharedProps.selectedPalette.base
                            border.width: SharedProps.defaultBorderWidth
                            border.color: SharedProps.selectedPalette.accent
                            radius: height * 0.5

                            Image {
                                id: searchIcon
                                anchors.left: parent.left
                                anchors.leftMargin: SharedProps.smallMargins
                                sourceSize.height: parent.height
                                source: "../images/newIcons/" + SharedProps.themePrefix + "search.svg"
                                opacity: 0.5
                            }

                            DefaultLabel {
                                id: searchFilter
                                anchors {
                                    left: searchIcon.right
                                    right: parent.right
                                    leftMargin: SharedProps.smallMargins
                                    rightMargin: parent.radius
                                    verticalCenter: parent.verticalCenter
                                }
                                text: ""
                                onTextChanged: (text) => {
                                    brushPresetsPanel.searchFilter = text.toLowerCase();
                                }

                            }

                            MouseArea {
                                id: searchAreaClick
                                anchors.fill: parent
                                onClicked: searchButton.clicked()
                            }
                        }

                        SimpleButton {
                            id: closeSearchButton
                            anchors.right: parent.right
                            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "closePanel.svg"
                            onClicked: {
                                console.log("Delete search filter");
                                searchFilter.text = "";
                            }
                        }
                    }

                    Rectangle {
                        id: brushListBackground
                        anchors {
                            top: searchArea.bottom
                            topMargin: searchArea.visible ? SharedProps.margins : 0
                            bottom: parent.bottom
                            left: parent.left
                            right: parent.right
                        }
                        color: SharedProps.selectedPalette.alternateBase

                        Flickable {
                            id: brushPresetList
                            anchors.fill: parent
                            contentWidth: brushPresetsFlow.width
                            contentHeight: brushPresetsFlow.height
                            pixelAligned: true
                            clip: true
                            flickableDirection: Flickable.VerticalFlick

                            Flow {
                                id: brushPresetsFlow
                                width: brushListBackground.width
                                Repeater {
                                    id: brushPresetsRepeater
                                    model: presetList
                                    delegate: BrushPresetButton {
                                        width: Math.floor(brushPresetsFlow.width / Math.floor(brushPresetsFlow.width / (1.5 * SharedProps.buttonSize)))
                                        onPressed: {
                                            presetTagPanelTimer.presetUid = this.uid; // qmllint disable missing-property
                                            presetTagPanelTimer.restart();
                                        }
                                        onCanceled: presetTagPanelTimer.stop();
                                        onReleased: presetTagPanelTimer.stop();
                                    }
                                    Component.onCompleted: {
                                        brushPresetsRepeater.itemAt(12).clicked(); // qmllint disable missing-property
                                    }
                                }

                                Timer {
                                    id: presetTagPanelTimer
                                    property string presetUid: ""
                                    interval: 500
                                    onTriggered: {
                                        brushPresetsPanel.childPanelSource = "../panels/BrushPresetTagsPanel.qml";
                                        brushPresetsPanel.childPanel.presetUid = this.presetUid; // qmllint disable missing-property
                                        var preset
                                        for(var presetIndex in presetArray) {
                                            if(presetArray[presetIndex].uid === presetUid) {
                                                preset = presetArray[presetIndex];
                                                break;
                                            }
                                        }
                                        brushPresetsPanel.childPanel.presetName = preset.name;
                                        brushPresetsPanel.childPanel.presetTags = preset.tags;
                                    }
                                }
                            }
                        }
                    }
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

    // Simpler copy of main preset list, to load in Search preset dialog
    Component {
        id: searchPresetList
        Rectangle {
            id: brushListBackground
            color: SharedProps.selectedPalette.accent

            // Hide close button of mobileTextField, as it doesn't make sense here as the filter acts anyway.
            Component.onCompleted: {
                mobileTextField.closeButton.visible = false; // qmllint disable unqualified
            }

            Connections {
                // qmllint disable unqualified
                target: mobileTextField
                function onTextChanged() {
                     mobileTextField.sourceItem.text = mobileTextField.text.toLowerCase();
                }
                // qmllint enable unqualified
                enabled: brushListBackground.visible
            }

            Flickable {
                id: brushPresetList
                anchors.fill: parent
                contentWidth: brushPresetsFlow.width
                contentHeight: brushPresetsFlow.height
                pixelAligned: true
                clip: true
                flickableDirection: Flickable.VerticalFlick

                Flow {
                    id: brushPresetsFlow
                    width: brushListBackground.width
                    Repeater {
                        id: brushPresetsRepeater
                        model: presetList
                        delegate: BrushPresetButton {
                            width: Math.floor(brushPresetsFlow.width / Math.floor(brushPresetsFlow.width / (1.5 * SharedProps.buttonSize)))
                        }
                    }
                }
            }
        }
    }

    ListModel {
        id: presetList

        function filterPresets(tag, searchFilter) {
            presetList.clear();
            var presetCount = -1;
            for(var presetIndex in presetArray) {
                var preset = presetArray[presetIndex];
                if(tag === "All" || preset.tags.includes(tag)) {
                    if(searchFilter === "" || preset.name.toLowerCase().includes(searchFilter)) {
                        presetCount += 1;
                        presetList.insert(presetCount, preset);
                    }
                }
            }
        }
    }

    property list<string> tagList: ["All", "Eraser", "Ink", "Paint", "Sketch", "Blend"]

    property var presetArray: [
        {
            "uid": "1", // fake uid for test
            "name": "a)_Eraser_Circle.kpp",
            "tags": ["Eraser"],
            "dirty": true // test dirty-preset icon
        },
        {
            "uid": "2",
            "name": "a)_Eraser_Small.kpp",
            "tags": ["Eraser"],
            "dirty": false
        },
        {
            "uid": "3",
            "name": "a)_Eraser_Soft.kpp",
            "tags": ["Eraser"],
            "dirty": false
        },
        {
            "uid": "4",
            "name": "d)_Ink-2_Fineliner.kpp",
            "tags": ["Ink"],
            "dirty": false
        },
        {
            "uid": "5",
            "name": "d)_Ink-3_Gpen.kpp",
            "tags": ["Ink"],
            "dirty": false
        },
        {
            "uid": "6",
            "name": "d)_Ink-4_Pen_Rough.kpp",
            "tags": ["Ink"],
            "dirty": false
        },
        {
            "uid": "7",
            "name": "b)_Airbrush_Soft.kpp",
            "tags": ["Paint"],
            "dirty": false
        },
        {
            "uid": "8",
            "name": "b)_Basic-3_Flow.kpp",
            "tags": ["Paint"],
            "dirty": false
        },
        {
            "uid": "9",
            "name": "b)_Basic-4_Flow_Opacity.kpp",
            "tags": ["Paint"],
            "dirty": false
        },
        {
            "uid": "10",
            "name": "b)_Basic-5_Size_default.kpp",
            "tags": ["Paint"],
            "dirty": false
        },
        {
            "uid": "11",
            "name": "b)_Basic-5_Size_Opacity.kpp",
            "tags": ["Paint"],
            "dirty": false
        },
        {
            "uid": "12",
            "name": "b)_Basic-6_Details.kpp",
            "tags": ["Paint"],
            "dirty": false
        },
        {
            "uid": "13",
            "name": "c)_Pencil-1_Hard.kpp",
            "tags": ["Sketch"],
            "dirty": false
        },
        {
            "uid": "14",
            "name": "c)_Pencil-2.kpp",
            "tags": ["Sketch"],
            "dirty": false
        },
        {
            "uid": "15",
            "name": "c)_Pencil-3_Large_4B.kpp",
            "tags": ["Sketch"],
            "dirty": false
        },
        {
            "uid": "16",
            "name": "k)_Blender_Basic.kpp",
            "tags": ["Blend"],
            "dirty": false
        },
        {
            "uid": "17",
            "name": "k)_Blender_Blur.kpp",
            "tags": ["Blend"],
            "dirty": false
        },
        {
            "uid": "18",
            "name": "k)_Blender_Knife_Edge.kpp",
            "tags": ["Blend"],
            "dirty": false
        },
        {
            "uid": "19",
            "name": "k)_Blender_Pixelize.kpp",
            "tags": ["Blend"],
            "dirty": false
        },
        {
            "uid": "20",
            "name": "k)_Blender_Rake.kpp",
            "tags": ["Blend"],
            "dirty": false
        }
    ]
}
