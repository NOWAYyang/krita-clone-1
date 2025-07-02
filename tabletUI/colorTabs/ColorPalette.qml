/* Krita - ColorPalette.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"
import "paletteComponents"

Item {
    id: paletteTab
    anchors.fill: parent
    property string title: qsTr("Color Palette")

    property bool paletteNotSaved: false
    property PaletteObject selectedPalette: testPalette
    property string selectedPaletteName: selectedPalette.title

    property Item selectedGroupName: null
    property Swatch selectedSwatch: null

    onSelectedPaletteChanged: {
        updateSwatchComboBoxModel();
    }

    function updateSwatchComboBoxModel() {
        swatchComboBox.menuList.model = []
        swatchComboBoxModel.length = 0
        var selectedIndex = -1
        var indexCounter = -1
        for(var i = 0; i < selectedPalette.groups.length; i++) {
            var group = selectedPalette.groups[i];
            for(var j = 0; j < group.swatches.length; j++) {
                var swatch = group.swatches[j];
                if(swatch.swatchColor != "#00000000") {
                    swatchComboBoxModel.push(group.swatches[j]);
                    indexCounter += 1;
                }
                if(swatch.selected) {
                    selectedIndex = indexCounter;
                }
            }
        }
        swatchComboBox.menuList.model = swatchComboBoxModel;
        swatchComboBox.menuIndex = selectedIndex;
    }

    function updateSelectedSwatch(_color) {
        selectedSwatch.swatchColor = _color
    }

    function selectGroupName(_groupName) {
        deselectAll();
        selectedGroupName = _groupName;
        selectedGroupName.selected = true;
    }

    function selectSwatch(_swatch) {
        deselectAll();
        selectedSwatch = _swatch;
        selectedSwatch.selected = true;
        if(selectedSwatch.swatchColor != "#00000000") {
            SharedProps.foregroundColor = selectedSwatch.swatchColor;
        } else {
            updateSelectedSwatch(SharedProps.foregroundColor);
            updateSwatchComboBoxModel();
        }
    }

    function deselectAll() {
        if(selectedGroupName) {
            selectedGroupName.selected = false;
            selectedGroupName = null;
        } else if(selectedSwatch) {
            selectedSwatch.selected = false
            selectedSwatch = null;
        }
    }

    Rectangle {
        id: paletteArea
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            bottom: swatchComboBox.top
            bottomMargin: SharedProps.margins
        }
        color: SharedProps.selectedPalette.alternateBase
    }

    Flickable {
        id: paletteFlickable
        anchors.fill: paletteArea
        contentWidth: groupsContainer.width
        contentHeight: groupsContainer.height
        pixelAligned: true
        clip: true
        flickableDirection: Flickable.AutoFlickIfNeeded

        Column {
            id: groupsContainer
            width: childrenRect.width
            height: childrenRect.height
            spacing: SharedProps.smallMargins

            Repeater {
                id: groupRepeater
                model: paletteTab.selectedPalette.groups
                delegate: PaletteGroupItem {
                    backgroundWidth: paletteArea.width
                    columns: paletteTab.selectedPalette.columns
                    onSelectGroupName: (groupName)=> {
                        paletteTab.selectGroupName(groupName);
                    }
                    onSelectSwatch: (swatch)=> {
                        paletteTab.selectSwatch(swatch);
                    }
                }
            }
        }
    }

    Item {
        anchors.fill: paletteArea

        Image {
            source: "../images/newIcons/" + SharedProps.themePrefix + "scrollArrow.svg"
            sourceSize.height: SharedProps.buttonSize
            anchors.horizontalCenter: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: !paletteFlickable.atXEnd
        }

        Image {
            source: "../images/newIcons/" + SharedProps.themePrefix + "scrollArrow.svg"
            sourceSize.height: SharedProps.buttonSize
            anchors.horizontalCenter: parent.left
            anchors.verticalCenter: parent.verticalCenter
            mirror: true
            visible: !paletteFlickable.atXBeginning
        }

        Image {
            source: "../images/newIcons/" + SharedProps.themePrefix + "scrollArrow.svg"
            sourceSize.height: SharedProps.buttonSize
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.bottom
            rotation: 90
            visible: !paletteFlickable.atYEnd
        }

        Image {
            source: "../images/newIcons/" + SharedProps.themePrefix + "scrollArrow.svg"
            sourceSize.height: SharedProps.buttonSize
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.top
            rotation: 270
            visible: !paletteFlickable.atYBeginning
        }
    }

    SimpleComboBox {
        id: swatchComboBox
        width: parent.width - swatchButtonsRow.width - 2 * SharedProps.margins
        anchors.bottom: paletteName.top
        anchors.bottomMargin: SharedProps.margins
        text: menuList.currentItem ? menuList.currentItem.text : "" // qmllint disable missing-property
        textLabel.anchors.leftMargin: SharedProps.buttonSize + SharedProps.smallMargins
        menuList.model: paletteTab.swatchComboBoxModel
        menuList.delegate: Rectangle {
            id: menuItem
            width: swatchComboBox.menuList.width
            height: SharedProps.buttonSize
            color: menuItem.index === swatchComboBox.menuList.currentIndex || listItemClick.pressed ?
                    SharedProps.selectedPalette.highlight : "transparent"

            required property int index
            required property Swatch modelData

            property bool selected: modelData.selected

            onSelectedChanged: {
                if(selected) {
                    swatchComboBox.menuIndex = menuItem.index;
                }
            }

            property string text: modelData.swatchId != "" ?
                modelData.swatchId + " - " + modelData.swatchName :
                modelData.swatchName

            function selectItem() {
                paletteTab.selectSwatch(modelData);
                swatchComboBox.checked = false;
            }

            Rectangle {
                id: swatchPreview
                x: SharedProps.smallMargins
                y: SharedProps.smallMargins
                width: SharedProps.buttonSize - SharedProps.margins
                height: width
                border.width: SharedProps.defaultBorderWidth
                border.color: SharedProps.selectedPalette.accent
                color: menuItem.modelData.swatchColor
            }

            DefaultLabel {
                anchors {
                    verticalCenter: parent.verticalCenter
                    right: parent.right
                    left: swatchPreview.right
                    margins: SharedProps.smallMargins
                    leftMargin: SharedProps.margins
                    rightMargin: SharedProps.margins
                }
                horizontalAlignment: Text.AlignLeft
                text: menuItem.text
                color: menuItem.index === swatchComboBox.menuList.currentIndex ||
                        listItemClick.pressed ?
                    SharedProps.selectedPalette.highlightedText :
                    SharedProps.selectedPalette.text
            }

            MouseArea {
                id: listItemClick
                anchors.fill: parent
                onClicked: {
                    menuItem.selectItem();
                }
            }
        }

        Rectangle {
            x: SharedProps.smallMargins
            y: SharedProps.smallMargins
            width: SharedProps.buttonSize - SharedProps.margins
            height: width
            border.width: SharedProps.defaultBorderWidth
            border.color: SharedProps.selectedPalette.accent
            visible: swatchComboBox.menuList.currentItem
            // qmllint disable missing-property
            color: visible ? swatchComboBox.menuList.currentItem.modelData.swatchColor :
                                "#00000000"
            // qmllint enable missing-property
        }
    }

    Row {
        id: swatchButtonsRow
        width: childrenRect.width
        height: childrenRect.height
        spacing: SharedProps.margins
        anchors.left: swatchComboBox.right
        anchors.leftMargin: SharedProps.margins
        anchors.top: swatchComboBox.top
        enabled: swatchComboBox.menuIndex != -1

        SimpleButton {
            id: editSwatchButton
            icon.source: "../images/copies/" + SharedProps.themePrefix + "document-edit.svg"
        }

        SimpleButton {
            id: deleteSwatchButton
            icon.source: "../images/layerbox/" + SharedProps.themePrefix + "deletelayer.svg"
        }
    }

    DefaultLabel {
        id: paletteName
        width: parent.width
        anchors.bottom: buttonsRow.top
        anchors.bottomMargin: SharedProps.margins
        font.italic: paletteTab.paletteNotSaved
        horizontalAlignment: Text.AlignLeft
        text: paletteTab.paletteNotSaved ? "*" + paletteTab.selectedPaletteName :
                paletteTab.selectedPaletteName
    }

    Row {
        id: buttonsRow
        width: parent.width
        height: SharedProps.buttonSize
        anchors.bottom: parent.bottom


    }

    property list<Swatch> swatchComboBoxModel: []

    property PaletteObject testPalette: PaletteObject {
        title: "My Test Palette"
        columns: 12
        groups: [
            SwatchGroup {
                groupTitle: "rootGroup"
                rows: 1
                swatches: [
                    Swatch {
                        swatchId: "1"
                        swatchName: "Color 1"
                        swatchColor: "#000011"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "2"
                        swatchName: "Color 2"
                        swatchColor: "#000022"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "3"
                        swatchName: "Color 3"
                        swatchColor: "#000033"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "4"
                        swatchName: "Color 4"
                        swatchColor: "#000044"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "5"
                        swatchName: "Color 5"
                        swatchColor: "#000055"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "6"
                        swatchName: "Color 6"
                        swatchColor: "#000066"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "7"
                        swatchName: "Color 7"
                        swatchColor: "#000077"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "8"
                        swatchName: "Color 8"
                        swatchColor: "#000088"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "9"
                        swatchName: "Color 9"
                        swatchColor: "#000099"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "10"
                        swatchName: "Color 10"
                        swatchColor: "#0000AA"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "11"
                        swatchName: "Color 11"
                        swatchColor: "#0000BB"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "12"
                        swatchName: "Color 12"
                        swatchColor: "#0000CC"
                        isSpot: false
                    }
                ]
            },
            SwatchGroup {
                groupTitle: "Group 1"
                rows: 2
                swatches: [
                    Swatch {
                        swatchId: "1"
                        swatchName: "Color 1"
                        swatchColor: "#000011"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "2"
                        swatchName: "Color 2"
                        swatchColor: "#000022"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "3"
                        swatchName: "Color 3"
                        swatchColor: "#000033"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "4"
                        swatchName: "Color 4"
                        swatchColor: "#000044"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "5"
                        swatchName: "Color 5"
                        swatchColor: "#000055"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "6"
                        swatchName: "Color 6"
                        swatchColor: "#000066"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "7"
                        swatchName: "Color 7"
                        swatchColor: "#000077"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "8"
                        swatchName: "Color 8"
                        swatchColor: "#000088"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "9"
                        swatchName: "Color 9"
                        swatchColor: "#000099"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "10"
                        swatchName: "Color 10"
                        swatchColor: "#0000AA"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "11"
                        swatchName: "Color 11"
                        swatchColor: "#0000BB"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "12"
                        swatchName: "Color 12"
                        swatchColor: "#0000CC"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: ""
                        swatchName: ""
                        swatchColor: "#00000000"
                        isSpot: false
                    }
                ]
            }
        ]
    }
}
