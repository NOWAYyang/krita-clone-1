/* Krita - BlendingModeBox.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: comboBoxButton
    height: SharedProps.buttonSize
    text: selectedBlendingMode
    opacity: enabled ? 1 : 0.3

    readonly property Item rootItem: Window.contentItem
    readonly property int maxHeight: Window.height
    property string selectedBlendingMode: ""

    function hideMenu() {
        checked = false;
        menuContainer.x = 0;
        menuContainer.y = 0;
        menuContainer.z = 0;
        menuContainer.parent = comboBoxButton;
    }

    function showMenu() {
        menuContainer.parent = Window.contentItem;
        // put the menu on top of all other items
        for(var i=0; i < Window.contentItem.children.length; i++) {
            var itemZ = Window.contentItem.children[i].z
            menuContainer.z = Math.max(menuContainer.z, itemZ);
        }
        positionMenu();
        checked = true;
        menuList.forceActiveFocus();
    }

    function positionMenu() {
        var buttonGlobalPosition = comboBoxButton.mapToItem(rootItem, 0, 0);
        var minY = 0;
        var maxY = rootItem.height - menuList.height;
        var menuGlobalY = Math.max(minY, Math.min(buttonGlobalPosition.y, maxY));
        menuContainer.y = menuGlobalY;
        menuContainer.x = buttonGlobalPosition.x;
    }

    background: Rectangle {
        width: comboBoxButton.width
        height: comboBoxButton.height
        radius: SharedProps.defaultRadius
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth
        color: comboBoxButton.down || comboBoxButton.checked ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.base
    }
    Text {
        text: comboBoxButton.text
        color: comboBoxButton.down ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
        height: SharedProps.labelHeight
        anchors {
            verticalCenter: parent.verticalCenter
            left: comboBoxButton.left
            right: comboBoxButton.right
            leftMargin: SharedProps.margins
            rightMargin: SharedProps.buttonSize + SharedProps.smallMargins * 2
        }
        font.pixelSize: height
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        fontSizeMode: Text.Fit
        elide: Text.ElideRight
    }

    Image {
        anchors {
            right: parent.right
            top: parent.top
            bottom: parent.bottom
            margins: SharedProps.smallMargins
        }
        width: height
        source: "../images/newIcons/" + SharedProps.themePrefix + "dropdownArrow.svg"
        sourceSize.width: width
    }

    onClicked: {
        if(checked) {
            hideMenu();
        } else {
            showMenu();
        }
    }

    Rectangle {
        id: menuContainer
        visible: comboBoxButton.checked
        width: comboBoxButton.width
        height: visible ? menuList.height + 2 * SharedProps.defaultBorderWidth : 0
        color: SharedProps.selectedPalette.base
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth

        Flickable {
            id: menuList
            x: SharedProps.defaultBorderWidth
            y: SharedProps.defaultBorderWidth
            width: parent.width - 2 * SharedProps.defaultBorderWidth
            height: Math.min(menuColumn.height, comboBoxButton.maxHeight)
            contentWidth: width
            contentHeight: menuColumn.height
            pixelAligned: true
            clip: true

            onHeightChanged: {
                if(menuContainer.visible) {
                    comboBoxButton.positionMenu();
                }
            }

            onActiveFocusChanged: {
                if(!activeFocus) {
                    comboBoxButton.checked = false;
                }
            }

            function updateFavorites() {
                // reload Favorites model
                categoryRepeater.itemAt(0).categoryModel = comboBoxButton.blendingModeList[0].blendingModes;
            }

            Column {
                id: menuColumn
                width: childrenRect.width
                height: childrenRect.height

                Repeater {
                    id: categoryRepeater
                    model: {
                        var model = [];
                        for(var i = 0; i < comboBoxButton.blendingModeList.length; i++) {
                            model.push(comboBoxButton.blendingModeList[i].categoryName)
                        }
                        return model;
                    }

                    FoldableSection {
                        id: categorySection
                        // index of the category
                        required property int index
                        required property string modelData
                        width: menuList.width
                        title: modelData
                        folded: index != 0;

                        property var categoryModel: comboBoxButton.blendingModeList[index].blendingModes

                        sectionComponent: Column {
                            id: categoryColumn
                            height: childrenRect.height
                            Repeater {
                                width: parent.width
                                model: categorySection.categoryModel

                                // blending mode item
                                Rectangle {
                                    id: blendingModeItem
                                    required property string modelData
                                    width: parent.width
                                    height: SharedProps.buttonSize
                                    color: itemClick.pressed ? SharedProps.selectedPalette.accent : "transparent"

                                    property bool isInFavorites: comboBoxButton.blendingModeList[0].blendingModes.includes(modelData);

                                    MouseArea {
                                        id: itemClick
                                        anchors.fill: parent
                                        onClicked: {
                                            comboBoxButton.selectedBlendingMode = blendingModeItem.modelData;
                                            comboBoxButton.checked = false
                                        }
                                    }

                                    SimpleCheckBox {
                                        id: favoritesCheck
                                        // hidden for favorites section
                                        visible: categorySection.index != 0
                                        width: visible ? height : 0
                                        // initial checked if blending mode is in favorites
                                        checked: blendingModeItem.isInFavorites

                                        onClicked: {
                                            var indexInList = comboBoxButton.blendingModeList[0].blendingModes.indexOf(blendingModeItem.modelData);
                                            if(checked && indexInList === -1) {
                                                comboBoxButton.blendingModeList[0].blendingModes.push(blendingModeItem.modelData);
                                                comboBoxButton.blendingModeList[0].blendingModes.sort();
                                            } else if(!checked && indexInList != -1) {
                                                comboBoxButton.blendingModeList[0].blendingModes.splice(indexInList, 1);
                                            }
                                            menuList.updateFavorites();
                                        }
                                    }

                                    DefaultLabel {
                                        text: blendingModeItem.modelData
                                        anchors {
                                            left: favoritesCheck.right
                                            right: parent.right
                                            margins: SharedProps.smallMargins
                                            verticalCenter: parent.verticalCenter
                                        }
                                        horizontalAlignment: Text.AlignLeft
                                        color: itemClick.pressed ? SharedProps.selectedPalette.highlightedText :
                                            SharedProps.selectedPalette.text
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // TODO: temporary simplified and reduced list; will need refactoring anyway to use the real model...
    property var blendingModeList: [
        {
            categoryName: qsTr("Favorites"),
            blendingModes: ["Addition", "Burn", "Color", "Color Dodge", "Darken", "Erase", "Lighten", "Luminosity", "Multiply", "Normal", "Overlay", "Saturation", "Screen", "Soft Light (SVG)"]
        },
        {
            categoryName: qsTr("Arithmetic"),
            blendingModes: ["Addition", "Divide", "Inverse Subtract", "Multiply", "Subtract"]
        },
        {
            categoryName: qsTr("Darken"),
            blendingModes: ["Burn", "Darken", "Darker Color", "Easy Burn", "Fog Darken"]
        },
        {
            categoryName: qsTr("HSY"),
            blendingModes: ["Color", "Hue", "Luminosity", "Saturation", "Tint"]
        },
        {
            categoryName: qsTr("Lighten"),
            blendingModes: ["Color Dodge", "Easy Dodge", "Flat Light", "Lighten", "Screen", "Soft Light (SVG)"]
        }
    ]
}

