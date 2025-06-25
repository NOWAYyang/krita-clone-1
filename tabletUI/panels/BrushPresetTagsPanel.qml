/* Krita - BrushPresetTagsPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: brushPresetTagsPanel
    title: qsTr("Selected Tags")
    sourceComponent: brushPresetTagsPanelComponent
    visible: true
    isChildPanel: true

    property string presetUid: ""
    property string presetName: ""
    property var presetTags: [] // Needs a var to be able to copy it back in brushPresetsPanel.presetArray

    Component.onCompleted: {
        brushPresetTagsPanel.previous.connect(refreshList);
        brushPresetTagsPanel.closed.connect(refreshList);
    }

    function refreshList() {
        // Update tag list of preset in presetArray
        // qmllint disable unqualified
        for(var presetIndex in brushPresetsPanel.presetArray) {
            if(brushPresetsPanel.presetArray[presetIndex].uid === brushPresetTagsPanel.presetUid) {
                brushPresetsPanel.presetArray[presetIndex].tags = brushPresetTagsPanel.presetTags;
            }
        }
        // Update list in preset selector
        brushPresetsPanel.refreshPresetList();
        // qmllint enable unqualified
    }

    Component {
        id: brushPresetTagsPanelComponent
        Item {
            Row {
                id: buttonRow
                width: parent.width
                height: SharedProps.buttonSize
                spacing: SharedProps.margins
                Image {
                    height: parent.height
                    width: parent.height
                    source: brushPresetTagsPanel.presetName != "" ? "../images/presetIcons/" + brushPresetTagsPanel.presetName : ""
                }
                DefaultLabel {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - SharedProps.buttonSize - SharedProps.margins
                    text: brushPresetTagsPanel.presetName.slice(0, -4)
                }
            }

            ListView {
                id: tagList
                anchors.top: buttonRow.bottom
                anchors.topMargin: SharedProps.margins
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                pixelAligned: true
                clip: true
                currentIndex: -1
                model: brushPresetsPanel.tagList.filter((tag) => tag != "All") // qmllint disable unqualified
                delegate: Rectangle {
                    id: listItem
                    required property int index
                    required property string modelData

                    width: tagList.width
                    height: SharedProps.buttonSize + SharedProps.defaultBorderWidth
                    color: SharedProps.selectedPalette.base

                    SimpleCheckBox {
                        id: checkBox
                        checked: brushPresetTagsPanel.presetTags.includes(listItem.modelData)
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        onClicked: {
                            if(checked && !brushPresetTagsPanel.presetTags.includes(listItem.modelData)) {
                                brushPresetTagsPanel.presetTags.push(listItem.modelData);

                            } else if(!checked && brushPresetTagsPanel.presetTags.includes(listItem.modelData)) {
                                    var tagIndex = brushPresetTagsPanel.presetTags.indexOf(listItem.modelData);
                                    brushPresetTagsPanel.presetTags.splice(tagIndex, 1);
                            }
                        }
                    }

                    Rectangle {
                        id: topLine
                        width: parent.width
                        height: SharedProps.defaultBorderWidth
                        anchors.top: parent.top
                        color: SharedProps.selectedPalette.accent
                    }

                    DefaultLabel {
                        anchors {
                            top: topLine.bottom
                            bottom: parent.bottom
                            left: checkBox.right
                            right: parent.right
                            margins: SharedProps.smallMargins
                        }
                        text: listItem.modelData
                    }
                }
            }
        }
    }
}

