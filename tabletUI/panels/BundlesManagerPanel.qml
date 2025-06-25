/* Krita - BundlesManagerPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: bundlesManagerPanel
    title: qsTr("Bundle List")
    sourceComponent: bundlesManagerPanelComponent
    visible: true
    isChildPanel: true

    Component {
        id: bundlesManagerPanelComponent
        Item {
            Row {
                id: buttonRow
                width: parent.width
                height: SharedProps.buttonSize
                Item {
                    id: addButtonArea
                    width: Math.floor(parent.width * 0.5)
                    height: parent.height

                    // Add bundle button
                    SimpleButton {
                        id: addButton
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon.source: "../images/layerbox/" + SharedProps.themePrefix + "addlayer.svg"

                        onClicked: {
                            console.log("Add a bundle, open file selector to select bundle file..."); // TODO ...
                        }
                    }
                }
                Item {
                    id: deleteButtonArea
                    width: addButtonArea.width
                    height: parent.height
                    // Delete bundle button
                    SimpleButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon.source: "../images/layerbox/" + SharedProps.themePrefix + "deletelayer.svg"
                        enabled: bundleList.currentIndex != -1
                        onClicked: {
                            deleteConfirmation.bundleToDelete = bundleList.currentItem.name; // qmllint disable missing-property
                            deleteConfirmation.visible = true;
                            console.log("Delete bundle " + deleteConfirmation.bundleToDelete + "?");
                        }
                    }
                }
            }

            ListModel {
                id: bundleListModel
                ListElement {
                    name: "Krita_3_Default_Resources.bundle"
                    icon: "../images/krita-3-bundle-preview.png"
                    selected: true
                }
                ListElement {
                    name: "Krita_4_Default_Resources.bundle"
                    icon: "../images/krita-4-bundle-preview.png"
                    selected: true
                }
            }

            ListView {
                id: bundleList
                anchors.top: buttonRow.bottom
                anchors.topMargin: SharedProps.margins
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                pixelAligned: true
                clip: true
                currentIndex: -1
                model: bundleListModel
                delegate: Rectangle {
                    id: listItem
                    required property int index
                    required property string name
                    required property string icon
                    required property bool selected

                    width: bundleList.width
                    height: SharedProps.buttonSize * 2 + SharedProps.defaultBorderWidth
                    color: bundleList.currentIndex === index ?
                        SharedProps.selectedPalette.accent :
                        SharedProps.selectedPalette.base

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            bundleList.currentIndex = listItem.index;
                        }
                    }

                    Rectangle {
                        id: topLine
                        width: parent.width
                        height: SharedProps.defaultBorderWidth
                        anchors.top: parent.top
                        color: SharedProps.selectedPalette.accent
                    }

                    SimpleCheckBox {
                        id: checkBox
                        checked: listItem.selected
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: Math.round(SharedProps.defaultBorderWidth * 0.5)
                    }

                    Image {
                        id: bundlePreview
                        source: listItem.icon
                        height: parent.height - 2 * SharedProps.smallMargins
                        width: height
                        anchors.left: checkBox.right
                        anchors.leftMargin: SharedProps.smallMargins
                        anchors.verticalCenter: checkBox.verticalCenter
                        fillMode: Image.PreserveAspectFit
                    }

                    DefaultLabel {
                        anchors {
                            left: bundlePreview.right
                            right: parent.right
                            margins: SharedProps.smallMargins
                            verticalCenter: checkBox.verticalCenter
                        }
                        text: listItem.name
                    }
                }
            }

            Rectangle {
                id: deleteConfirmation
                visible: false
                anchors.fill: bundleList
                color: SharedProps.selectedPalette.base

                property string bundleToDelete: ""

                function deleteBundle() {
                    bundleListModel.remove(bundleList.currentIndex, 1); // TODO actually delete file...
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
                    text: qsTr("Are you sure you want to delete this bundle?") + "<br><br>" + deleteConfirmation.bundleToDelete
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
                            deleteConfirmation.deleteBundle();
                            deleteConfirmation.visible = false;
                        }
                    }

                    TextButton {
                        text: qsTr("No")
                        width: yesButton.width
                        height: SharedProps.buttonSize
                        onClicked: {
                            deleteConfirmation.visible = false;
                        }
                    }
                }
            }
        }
    }
}

