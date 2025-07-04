/* Krita - ResourceSelector.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: resourceSelector
    anchors.fill: parent

    required property list<string> tagList
    required property var resourceArray

    // parentPanel needs to be the ResourceSelector's parent PopUpPanel, and contain properties resourceName and resourceTags
    required property PopUpPanel parentPanel
    // used to display resource in selector and search field
    required property Component resourceItemComponent

    property string selectedTag: ""
    property string searchFilter: ""

    // property for the search mobileTextField
    property string searchFieldTitle: ""

    // property for TagsManagerPanel
    property string tipsText: ""

    // used in custom initSelector in BrushPresetsPanel
    property alias resourcesRepeater: resourcesRepeater

    // used to customize optional component in search field
    property alias searchResourceList: searchResourceList

    onSelectedTagChanged: {
        refreshResourceList();
    }

    onSearchFilterChanged: {
        refreshResourceList();
    }

    Component.onCompleted: {
        selectedTag = "All";
    }

    function refreshResourceList() {
        resourcesList.filterResources(selectedTag, resourceSelector.searchFilter);
    }

    ListModel {
        id: resourcesList

        function filterResources(_tag, _searchFilter) {
            resourcesList.clear();
            var resourceCount = -1;
            for(var resourceIndex in resourceSelector.resourceArray) {
                var resource = resourceSelector.resourceArray[resourceIndex];
                if(_tag === "All" || resource.tags.includes(_tag)) {
                    if(_searchFilter === "" || resource.name.toLowerCase().includes(_searchFilter)) {
                        resourceCount += 1;
                        resourcesList.insert(resourceCount, resource);
                    }
                }
            }
        }
    }

    Row {
        id: topRow
        z: 100
        spacing: SharedProps.smallMargins
        width: parent.width
        SimpleComboBox {
            id: tagSelector
            width: parent.width - 3 * (SharedProps.buttonSize + SharedProps.smallMargins)
            menuContent: resourceSelector.tagList
            currentIndex: 0

            onTextChanged: {
                resourceSelector.selectedTag = text;
            }
        }
        SimpleButton {
            id: searchButton
            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "search.svg"
            onClicked: {
                mobileTextField.open(resourceSelector.searchFieldTitle, searchFilter.text, // qmllint disable unqualified
                    qsTr("Search"), "", searchResourceList, searchFilter)
            }
        }
        SimpleButton {
            id: createTagButton
            icon.source: "../images/copies/" + SharedProps.themePrefix + "bookmarks.svg"
            onClicked: {
                resourceSelector.parentPanel.childPanelLoader.setSource("../panels/TagsManagerPanel.qml",
                    { parentSelector: resourceSelector });
            }
        }
        SimpleButton {
            id: manageBundlesButton
            icon.source: "../images/copies/" + SharedProps.themePrefix + "bundle_archive.svg"
            onClicked: {
                resourceSelector.parentPanel.childPanelLoader.setSource("../panels/BundlesManagerPanel.qml");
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
                    resourceSelector.searchFilter = text.toLowerCase();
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
        id: resourcesListBackground
        anchors {
            top: searchArea.bottom
            topMargin: searchArea.visible ? SharedProps.margins : 0
            bottom: parent.bottom
            left: parent.left
            right: parent.right
        }
        color: SharedProps.selectedPalette.alternateBase

        Flickable {
            id: resourcesFlickable
            anchors.fill: parent
            contentWidth: resourcesFlow.width
            contentHeight: resourcesFlow.height
            pixelAligned: true
            clip: true
            flickableDirection: Flickable.VerticalFlick

            Flow {
                id: resourcesFlow
                width: resourcesListBackground.width
                Repeater {
                    id: resourcesRepeater
                    model: resourcesList
                    delegate: resourceSelector.resourceItemComponent

                    onItemAdded: (index, item)=> {
                        item.onPressed.connect(function() {
                            tagPanelTimer.resourceUid = item.uid; // qmllint disable missing-property
                            tagPanelTimer.restart();
                        });
                        item.onCanceled.connect(function() {
                            tagPanelTimer.stop();
                        });
                        item.onReleased.connect(function() {
                            tagPanelTimer.stop();
                        });
                    }
                }

                Timer {
                    id: tagPanelTimer
                    property string resourceUid: ""
                    interval: 500
                    onTriggered: {
                        resourceSelector.parentPanel.childPanelLoader.setSource("../panels/ResourceTagsPanel.qml",
                            {   parentSelector: resourceSelector,
                                resourceUid: this.resourceUid   }); // qmllint disable missing-property
                        var resource
                        for(var resourceIndex in resourceArray) {
                            if(resourceArray[resourceIndex].uid === resourceUid) {
                                resource = resourceArray[resourceIndex];
                                break;
                            }
                        }
                        resourceSelector.parentPanel.childPanel.resourceName = resource.name;
                        resourceSelector.parentPanel.childPanel.resourceIcon = resource.iconSource;
                        resourceSelector.parentPanel.childPanel.resourceTags = resource.tags;
                    }
                }
            }
        }
    }

    // Simpler copy of main preset list, to load in Search preset dialog
    Component {
        id: searchResourceList
        Rectangle {
            id: listBackground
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
                enabled: listBackground.visible
            }

            Flickable {
                id: listFlickable
                anchors.fill: parent
                contentWidth: width
                contentHeight: bla.height
                pixelAligned: true
                clip: true
                flickableDirection: Flickable.VerticalFlick

                Flow {
                    id: bla
                    width: parent.width
                    height: childrenRect.height
                    Repeater {
                        id: listRepeater
                        model: resourcesList
                        delegate: resourceSelector.resourceItemComponent
                    }
                }
            }
        }
    }
}
