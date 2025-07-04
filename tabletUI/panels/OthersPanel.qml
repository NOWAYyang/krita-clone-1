/* Krita - OthersPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: othersPanel
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    title: qsTr("Others")
    sourceComponent: othersPanelComponent

    property ListModel panelSelectorModel: ListModel {
        ListElement {
            modelData: "document-info.svg"
            iconFolder: "../images/newIcons/"
            panelComponent: "otherPanels/InfoPanel.qml"
            panelName: qsTr("Document info")
            checkable: false
            buttonVisible: true
        }
        ListElement {
            modelData: "configure.svg"
            iconFolder: "../images/copies/"
            panelComponent: "otherPanels/SettingsPanel.qml"
            panelName: qsTr("Settings")
            checkable: false
            buttonVisible: true
        }
        ListElement {
            modelData: "placeHolder-icon.svg"
            iconFolder: "../images/newIcons/"
            panelComponent: "otherPanels/OptionalPanel.qml"
            panelName: qsTr("Optional Panel 1")
            checkable: true
            buttonVisible: true
        }
        ListElement {
            modelData: "placeHolder-icon.svg"
            iconFolder: "../images/newIcons/"
            panelComponent: "otherPanels/OptionalPanel.qml"
            panelName: qsTr("Optional Panel 2")
            checkable: true
            buttonVisible: true
        }
        ListElement {
            modelData: "placeHolder-icon.svg"
            iconFolder: "../images/newIcons/"
            panelComponent: "otherPanels/OptionalPanel.qml"
            panelName: qsTr("Optional Panel 3")
            checkable: true
            buttonVisible: true
        }
        ListElement {
            modelData: "placeHolder-icon.svg"
            iconFolder: "../images/newIcons/"
            panelComponent: "otherPanels/OptionalPanel.qml"
            panelName: qsTr("Optional Panel 4")
            checkable: true
            buttonVisible: true
        }
        ListElement {
            modelData: "placeHolder-icon.svg"
            iconFolder: "../images/newIcons/"
            panelComponent: "otherPanels/OptionalPanel.qml"
            panelName: qsTr("Optional Panel 5")
            checkable: true
            buttonVisible: true
        }
        ListElement {
            modelData: "placeHolder-icon.svg"
            iconFolder: "../images/newIcons/"
            panelComponent: "otherPanels/OptionalPanel.qml"
            panelName: qsTr("Optional Panel 6")
            checkable: true
            buttonVisible: true
        }
        ListElement {
            modelData: "placeHolder-icon.svg"
            iconFolder: "../images/newIcons/"
            panelComponent: "otherPanels/OptionalPanel.qml"
            panelName: qsTr("Optional Panel 7")
            checkable: true
            buttonVisible: true
        }
    }

    Component {
        id: othersPanelComponent
        Item {
            id: othersPanelContainer
            anchors.fill: parent

            Component.onCompleted: {
                setPanel(0);
            }

            function setPanel(panelIndex) {
                var selectedIndex = 0;
                if(othersPanel.panelSelectorModel.get(panelIndex).buttonVisible) {
                    selectedIndex = panelIndex;
                } else {
                    for(var i = 0; i < othersPanel.panelSelectorModel.count; i++) {
                        if(othersPanel.panelSelectorModel.get(i).buttonVisible) {
                            selectedIndex = i;
                            break;
                        }
                    }
                }
                panelSelector.currentIndex = selectedIndex;
                panelLoader.source = othersPanel.panelSelectorModel.get(selectedIndex).panelComponent;
                othersPanel.title = othersPanel.panelSelectorModel.get(selectedIndex).panelName;
            }

            HorizontalScrollBar {
                id: panelSelector
                anchors.top: parent.top
                anchors.left: parent.left
                width: parent.width - selectorSettingsButton.width

                property int currentIndex: 0

                model: othersPanel.panelSelectorModel
                delegate: TabIconButton {
                    required property bool buttonVisible
                    required property string iconFolder
                    visible: buttonVisible

                    onButtonVisibleChanged: {
                        // if selected button becomes not visible, select first visible button...
                        if(!buttonVisible && panelSelector.currentIndex === index) {
                            othersPanelContainer.setPanel(0);
                        }
                    }

                    iconSource: iconFolder + SharedProps.themePrefix + modelData

                    checked: index === panelSelector.currentIndex;
                    onClicked: {
                        othersPanelContainer.setPanel(index);
                    }
                }
            }

            SimpleButton {
                id: selectorSettingsButton
                anchors.top: parent.top
                anchors.right: parent.right
                icon.source: "../images/newIcons/" + SharedProps.themePrefix + "kebabMenu.svg"
                onClicked: {
                    othersPanel.childPanelSource = "../panels/OthersSettingsPanel.qml";
                    console.log("Open Others panel settings...");
                }
            }

            Loader {
                id: panelLoader
                source: ""
                anchors {
                    top: panelSelector.bottom
                    bottom: parent.bottom
                    left: parent.left
                    right: parent.right
                    topMargin: SharedProps.margins
                }
            }
        }
    }
}

