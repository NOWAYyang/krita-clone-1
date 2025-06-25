/* Krita - TagsManagerPanel.qml
*
* SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
*
* SPDX-License-Identifier: GPL-3.0-or-later
*/

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: tagsManagerPanel
    title: qsTr("Tag List")
    sourceComponent: tagsManagerPanelComponent
    visible: true
    isChildPanel: true

    Component {
        id: tagsManagerPanelComponent
        Item {
            Rectangle {
                id: tipsContainer
                color: SharedProps.selectedPalette.alternateBase
                width: parent.width
                height: tips.contentHeight + SharedProps.margins

                Text {
                    id: tips
                    anchors.centerIn: parent
                    width: parent.width - SharedProps.margins
                    color: SharedProps.selectedPalette.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: SharedProps.labelHeight * 0.7
                    wrapMode: Text.Wrap
                    text: qsTr("Tips: Long Press on a brush preset to set its tags.")
                }
            }

            Row {
                id: buttonRow
                width: parent.width
                height: SharedProps.buttonSize
                anchors.top: tipsContainer.bottom
                anchors.topMargin: SharedProps.smallMargins

                Item {
                    id: addButtonArea
                    width: Math.floor(parent.width / 3)
                    height: parent.height

                    // Add tag button
                    SimpleButton {
                        id: addButton
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon.source: "../images/layerbox/" + SharedProps.themePrefix + "addlayer.svg"

                        onClicked: {
                            console.log("Add tag dialog");
                            // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
                            mobileTextField.open(qsTr("Add tag"), "", qsTr("New tag"), "^\\S.*", null, addTagRecipient) // qmllint disable unqualified
                        }

                        Item {
                            id: addTagRecipient
                            property string text: ""
                            onTextChanged: {
                                if(text != "") {
                                    console.log("create new tag " + text);
                                    // qmllint disable unqualified
                                    if(brushPresetsPanel.tagList.includes(text)) {
                                        console.log("Tag already exists, skipping."); // TODO visual feedback
                                    } else {
                                        brushPresetsPanel.tagList.push(text);
                                    }
                                    // qmllint enable unqualified
                                    text = "";
                                }
                            }
                        }
                    }
                }
                Item {
                    id: editButtonArea
                    width: addButtonArea.width
                    height: parent.height
                    // Edit tag button
                    SimpleButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon.source: "../images/copies/" + SharedProps.themePrefix + "document-edit.svg"
                        enabled: tagList.currentIndex != -1
                        onClicked: {
                            console.log("Edit tag dialog");
                            editTagRecipient.initialTag = brushPresetsPanel.tagList[tagList.currentIndex + 1]; // qmllint disable unqualified
                            // Same RegExp as in addButton
                            mobileTextField.open(qsTr("Edit tag"), editTagRecipient.initialTag, "", "^\\S.*", null, editTagRecipient)
                        }

                        Item {
                            id: editTagRecipient
                            property string text: ""
                            property string initialTag: ""
                            onTextChanged: {
                                if(text != "") {
                                    console.log("Edit tag " + initialTag + " to " + text);
                                    if(brushPresetsPanel.tagList.includes(text)) {  // qmllint disable unqualified
                                        console.log("Tag already exists, skipping.");                                          // TODO visual feedback
                                    } else {
                                        // Edit tag in tag list
                                        var initialTagIndex = brushPresetsPanel.tagList.indexOf(initialTag);
                                        brushPresetsPanel.tagList[initialTagIndex] = text;
                                        // Edit tag in all presets using it
                                        for(var presetIndex in brushPresetsPanel.presetArray) {
                                            var tagInPresetIndex = brushPresetsPanel.presetArray[presetIndex].tags.indexOf(initialTag);
                                            if(tagInPresetIndex != -1) {
                                                brushPresetsPanel.presetArray[presetIndex].tags[tagInPresetIndex] = text;
                                            }
                                        }
                                    }
                                    text = "";
                                }
                            }
                        }
                    }
                }
                Item {
                    id: deleteButtonArea
                    width: addButtonArea.width
                    height: parent.height
                    // Delete tag button
                    SimpleButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon.source: "../images/layerbox/" + SharedProps.themePrefix + "deletelayer.svg"
                        enabled: tagList.currentIndex != -1
                        onClicked: {
                            deleteTagConfirmation.tagToDelete = tagList.currentItem.modelData; // qmllint disable missing-property
                            deleteTagConfirmation.visible = true;
                            console.log("Delete tag " + deleteTagConfirmation.tagToDelete + "?");
                        }
                    }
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
                    color: tagList.currentIndex === index ?
                        SharedProps.selectedPalette.accent :
                        SharedProps.selectedPalette.base

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            tagList.currentIndex = listItem.index;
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
                            left: parent.left
                            right: parent.right
                            margins: SharedProps.smallMargins
                        }
                        text: listItem.modelData
                    }
                }
            }

            Rectangle {
                id: deleteTagConfirmation
                visible: false
                anchors.fill: tagList
                color: SharedProps.selectedPalette.base

                property string tagToDelete: ""

                function deleteTag() {
                    // delete tag from tag list
                    var tagIndex = brushPresetsPanel.tagList.indexOf(tagToDelete); // qmllint disable unqualified
                    if(tagIndex != -1) {
                        brushPresetsPanel.tagList.splice(tagIndex, 1);
                    }
                    // delete tag from all presets using it
                    for(var presetIndex in brushPresetsPanel.presetArray) {
                        var tagInPresetIndex = brushPresetsPanel.presetArray[presetIndex].tags.indexOf(tagToDelete);
                        if(tagInPresetIndex != -1) {
                            brushPresetsPanel.presetArray[presetIndex].tags.splice(tagInPresetIndex, 1);
                        }
                    }
                }

                Text {
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        bottom: confirmationButtons.top
                        margins: SharedProps.margins
                    }
                    color: SharedProps.selectedPalette.text
                    font.pixelSize: SharedProps.labelHeight
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    fontSizeMode: Text.Fit
                    text: qsTr("Are you sure you want to delete this tag?") + "<br><br>" + deleteTagConfirmation.tagToDelete
                }
                Row {
                    id: confirmationButtons
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins
                    anchors.bottom: parent.bottom
                    TextButton {
                        id: yesButton
                        text: qsTr("Yes")
                        width: (parent.width - SharedProps.margins) * 0.5
                        height: SharedProps.buttonSize
                        onClicked: {
                            deleteTagConfirmation.deleteTag();
                            deleteTagConfirmation.visible = false;
                        }
                    }

                    TextButton {
                        text: qsTr("No")
                        width: yesButton.width
                        height: SharedProps.buttonSize
                        onClicked: {
                            deleteTagConfirmation.visible = false;
                        }
                    }
                }
            }
        }
    }
}
