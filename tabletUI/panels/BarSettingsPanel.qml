/* Krita - BarSettingsPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: barSettingsPanel
    title: qsTr("Quick Access Bar Settings")
    anchors.top: topBar.bottom // qmllint disable unqualified
    anchors.bottom: parent.bottom
    sourceComponent: barSettingsComponent

    Component {
        id: barSettingsComponent
        Item {
            Row {
                id: buttonRow
                width: parent.width
                height: SharedProps.buttonSize
                Item {
                    id: upButton
                    width: Math.floor(parent.width / 3)
                    height: parent.height
                    SimpleButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon.source: "../images/copies/" + SharedProps.themePrefix + "arrowup.svg"
                        enabled: settingsList.currentIndex > 0

                        onClicked: {
                            SharedProps.barButtonsModel.move(settingsList.currentIndex, settingsList.currentIndex - 1, 1);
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
                            SharedProps.barButtonsModel.move(settingsList.currentIndex, settingsList.currentIndex + 1, 1);
                        }
                    }
                }
                Item {
                    id: resetButton
                    width: upButton.width
                    height: parent.height
                    SimpleButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon.source: "../images/copies/" + SharedProps.themePrefix + "reload-preset.svg"

                        onClicked: {
                            settingsList.model = undefined; // unset model to avoid path errors while resetting properties
                            for(var i = 0; i < SharedProps.defaultBarButtonsModel.count; i++) {
                                var originalListItem = SharedProps.defaultBarButtonsModel.get(i);
                                SharedProps.barButtonsModel.setProperty(i, "buttonSource", originalListItem.buttonSource);
                                SharedProps.barButtonsModel.setProperty(i, "selected", originalListItem.selected);
                                SharedProps.barButtonsModel.setProperty(i, "checkable", originalListItem.checkable);
                                SharedProps.barButtonsModel.setProperty(i, "iconName", originalListItem.iconName);
                                SharedProps.barButtonsModel.setProperty(i, "iconFolder", originalListItem.iconFolder);
                                SharedProps.barButtonsModel.setProperty(i, "text", originalListItem.text);
                            }
                            settingsList.model = Qt.binding(function() { return SharedProps.barButtonsModel });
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
                model: SharedProps.barButtonsModel
                delegate: Rectangle {
                    id: listItem
                    required property int index
                    required property string buttonSource
                    required property bool selected
                    required property bool checkable
                    required property string iconName
                    required property string iconFolder
                    required property string text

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
                        checked: listItem.selected
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        onCheckedChanged: {
                            SharedProps.barButtonsModel.setProperty(listItem.index, "selected", checked);
                        }
                    }

                    DefaultLabel {
                        anchors.left: checkBox.right
                        anchors.right: itemIcon.left
                        anchors.margins: SharedProps.smallMargins
                        anchors.verticalCenter: checkBox.verticalCenter
                        text: listItem.text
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
                        source: "../images/" + listItem.iconFolder + "/" + SharedProps.themePrefix + listItem.iconName
                        sourceSize.width: width
                        sourceSize.height: height
                    }
                }
            }
        }
    }
}
