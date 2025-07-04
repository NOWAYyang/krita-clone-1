/* Krita - OthersSettingsPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: othersSettingsPanel
    title: qsTr("Others Panel Settings")
    sourceComponent: othersSettingsComponent
    visible: true
    isChildPanel: true

    Component {
        id: othersSettingsComponent
        Item {
            Row {
                id: buttonRow
                width: parent.width
                height: SharedProps.buttonSize
                Item {
                    id: upButton
                    width: Math.floor(parent.width * 0.5)
                    height: parent.height
                    SimpleButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon.source: "../images/copies/" + SharedProps.themePrefix + "arrowup.svg"
                        enabled: settingsList.currentIndex > 0

                        onClicked: {
                            othersPanel.panelSelectorModel.move(settingsList.currentIndex, settingsList.currentIndex - 1, 1); // qmllint disable unqualified
                        }
                    }
                }
                Item {
                    id: downButton
                    width: upButton.width
                    height: parent.height
                    SimpleButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon.source: "../images/copies/" + SharedProps.themePrefix + "arrowdown.svg"

                        enabled: settingsList.currentIndex < settingsList.count - 1

                        onClicked: {
                            othersPanel.panelSelectorModel.move(settingsList.currentIndex, settingsList.currentIndex + 1, 1); // qmllint disable unqualified
                        }
                    }
                }
            }
            ListView {
                id: settingsList
                anchors.top: buttonRow.bottom
                anchors.topMargin: SharedProps.margins
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                pixelAligned: true
                clip: true
                model: othersPanel.panelSelectorModel // qmllint disable unqualified
                delegate: Rectangle {
                    id: listItem
                    required property int index
                    required property string modelData
                    required property string iconFolder
                    required property string panelName
                    required property bool checkable
                    required property bool buttonVisible


                    width: settingsList.width
                    height: SharedProps.buttonSize + SharedProps.defaultBorderWidth
                    color: settingsList.currentIndex === index ?
                        SharedProps.selectedPalette.accent :
                        SharedProps.selectedPalette.base

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            settingsList.currentIndex = listItem.index;
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: SharedProps.defaultBorderWidth
                        anchors.top: parent.top
                        color: SharedProps.selectedPalette.accent
                    }

                    SimpleCheckBox {
                        id: checkBox
                        enabled: listItem.checkable
                        checked: listItem.buttonVisible
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        onCheckedChanged: {
                            othersPanel.panelSelectorModel.setProperty(listItem.index, "buttonVisible", checked); // qmllint disable unqualified
                        }
                    }

                    DefaultLabel {
                        anchors.left: checkBox.right
                        anchors.right: itemIcon.left
                        anchors.margins: SharedProps.smallMargins
                        anchors.verticalCenter: checkBox.verticalCenter
                        text: listItem.panelName
                    }

                    Image {
                        id: itemIcon
                        anchors {
                            top: checkBox.top
                            bottom: checkBox.bottom
                            right: parent.right
                            margins: SharedProps.smallMargins
                        }
                        width: height
                        source: listItem.iconFolder + SharedProps.themePrefix + listItem.modelData
                        sourceSize.width: width
                        sourceSize.height: height
                    }
                }
            }
        }
    }
}

