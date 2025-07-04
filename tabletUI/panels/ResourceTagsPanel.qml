/* Krita - ResourceTagsPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: resourceTagsPanel
    title: qsTr("Selected Tags")
    sourceComponent: resourceTagsPanelComponent
    visible: true
    isChildPanel: true

    required property ResourceSelector parentSelector
    required property string resourceUid
    property string resourceName: ""
    property var resourceTags: [] // Needs a var to be able to copy it back in brushPresetsPanel.presetArray

    Component.onCompleted: {
        resourceTagsPanel.previous.connect(refreshList);
        resourceTagsPanel.closed.connect(refreshList);
    }

    function refreshList() {
        // Update tag list of resource in resourceArray
        for(var resourceIndex in parentSelector.resourceArray) {
            if(parentSelector.resourceArray[resourceIndex].uid === resourceTagsPanel.resourceUid) {
                parentSelector.resourceArray[resourceIndex].tags = resourceTagsPanel.resourceTags;
            }
        }
        // Update list in preset selector
        parentSelector.refreshResourceList();
    }

    Component {
        id: resourceTagsPanelComponent
        Item {
            Row {
                id: buttonRow
                width: parent.width
                height: SharedProps.buttonSize
                spacing: SharedProps.margins
                Image {
                    height: parent.height
                    width: parent.height
                    source: resourceTagsPanel.resourceName != "" ? "../images/presetIcons/" + resourceTagsPanel.resourceName : ""
                }
                DefaultLabel {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - SharedProps.buttonSize - SharedProps.margins
                    text: resourceTagsPanel.resourceName.slice(0, -4)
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
                model: resourceTagsPanel.parentSelector.tagList.filter((tag) => tag != "All") // qmllint disable unqualified
                delegate: Rectangle {
                    id: listItem
                    required property int index
                    required property string modelData

                    width: tagList.width
                    height: SharedProps.buttonSize + SharedProps.defaultBorderWidth
                    color: SharedProps.selectedPalette.base

                    SimpleCheckBox {
                        id: checkBox
                        checked: resourceTagsPanel.resourceTags.includes(listItem.modelData)
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        onClicked: {
                            if(checked && !resourceTagsPanel.resourceTags.includes(listItem.modelData)) {
                                resourceTagsPanel.resourceTags.push(listItem.modelData);

                            } else if(!checked && resourceTagsPanel.resourceTags.includes(listItem.modelData)) {
                                    var tagIndex = resourceTagsPanel.resourceTags.indexOf(listItem.modelData);
                                    resourceTagsPanel.resourceTags.splice(tagIndex, 1);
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

