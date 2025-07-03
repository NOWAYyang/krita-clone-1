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
    property bool paletteLocked: false
    property PaletteObject selectedPalette: testPalette
    property string selectedPaletteName: selectedPalette.title

    property Item selectedGroupName: null
    property Swatch selectedSwatch: null

    readonly property color selectedColor: SharedProps.foregroundColor
    onSelectedColorChanged: {
        if(selectedSwatch && selectedColor != selectedSwatch.swatchColor) {
            swatchComboBox.currentIndex = -1;
            selectedSwatch.selected = false;
            selectedSwatch = null;
        }
    }

    required property PopUpPanel colorsPanel

    onSelectedPaletteChanged: {
        updateSwatchComboBoxModel();
    }

    function updateSwatchComboBoxModel() {
        swatchComboBox.currentIndex = -1;
        swatchComboBox.menuList.model = [];
        swatchComboBoxModel.length = 0;
        var selectedIndex = -1;
        var indexCounter = -1;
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
        swatchComboBox.currentIndex = selectedIndex;
    }

    function updateSelectedSwatch(_color) {
        if(!paletteTab.paletteLocked) {
            selectedSwatch.swatchColor = _color;
            paletteTab.paletteNotSaved = true;
        }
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
        } else if(!paletteTab.paletteLocked) {
            updateSelectedSwatch(SharedProps.foregroundColor);
            updateSwatchComboBoxModel();
        }
        if(swatchComboBox.currentIndex === -1) {
            updateListIndex();
        }
    }

    // this is needed as the list item can not automatically set currentIndex from selected value
    // if it's out of the ListView's cacheBuffer...
    // Could be removed if swatches stored their global index directly.
    function updateListIndex() {
        for(var i = 0; i < swatchComboBoxModel.length; i++) {
            if(swatchComboBoxModel[i].selected) {
                swatchComboBox.currentIndex = i;
                return;
            }
        }
    }

    function deselectAll() {
        swatchComboBox.currentIndex = -1;
        if(selectedGroupName) {
            selectedGroupName.selected = false;
            selectedGroupName = null;
        } else if(selectedSwatch) {
            selectedSwatch.selected = false;
            selectedSwatch = null;
        }
    }

    function clearSelectedSwatch() {
        selectedSwatch.swatchId = "";
        selectedSwatch.swatchName = "";
        selectedSwatch.isSpot = false;
        selectedSwatch.selected = false;
        updateSelectedSwatch("#00000000");
        updateSwatchComboBoxModel();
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
                    paletteLocked: paletteTab.paletteLocked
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

        property Swatch currentSwatch: currentIndex > -1 ?
            paletteTab.swatchComboBoxModel[currentIndex] : null

        currentIndex: -1
        width: parent.width - swatchButtonsRow.width - 2 * SharedProps.margins
        anchors.bottom: paletteButton.top
        anchors.bottomMargin: SharedProps.margins
        text: currentSwatch ? (currentSwatch.swatchId != "" ?
                    currentSwatch.swatchId + " - " + currentSwatch.swatchName :
                    currentSwatch.swatchName) : ""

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
                    swatchComboBox.currentIndex = menuItem.index;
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
            visible: swatchComboBox.currentSwatch
            color: visible ? swatchComboBox.currentSwatch.swatchColor : "#00000000"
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
        enabled: swatchComboBox.currentIndex != -1 && !paletteTab.paletteLocked

        SimpleButton {
            id: editSwatchButton
            icon.source: "../images/copies/" + SharedProps.themePrefix + "document-edit.svg"
            onClicked: {
                paletteTab.colorsPanel.childPanelSource = "../panels/EditSwatchPanel.qml";
                paletteTab.colorsPanel.childPanel.selectedSwatch = paletteTab.selectedSwatch;
            }
        }

        SimpleButton {
            id: deleteSwatchButton
            icon.source: "../images/layerbox/" + SharedProps.themePrefix + "deletelayer.svg"
            onClicked: {
                paletteTab.clearSelectedSwatch();
            }
        }
    }

    TextButton {
        id: paletteButton
        width: parent.width
        anchors.bottom: buttonsRow.top
        anchors.bottomMargin: SharedProps.margins
        font.italic: paletteTab.paletteNotSaved
        text: paletteTab.paletteNotSaved ? "*" + paletteTab.selectedPaletteName :
        paletteTab.selectedPaletteName

    }

    Row {
        id: buttonsRow
        width: childrenRect.width
        height: SharedProps.buttonSize
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        layoutDirection: Qt.LeftToRight
        spacing: SharedProps.margins

        FgBgSwitch {
        }

        SimpleButton {
            id: paletteEditorButton
            icon.source: "../images/copies/" + SharedProps.themePrefix + "palette-edit.svg"
            enabled: !paletteTab.paletteLocked
            onClicked: {
                paletteTab.colorsPanel.childPanelSource = "../panels/EditPalettePanel.qml";
                paletteTab.colorsPanel.childPanel.selectedPalette = paletteTab.selectedPalette;
            }
        }

        SimpleButton {
            id: savePaletteButton
            icon.source: "../images/copies/" + SharedProps.themePrefix + "document-save.svg"
            enabled: !paletteTab.paletteLocked
            onClicked: {
                console.log("Save palette") // TODO
                paletteTab.paletteNotSaved = false;
            }
        }

        SimpleButton {
            id: lockPaletteButton
            icon.source: checked ?
                "../images/copies/" + SharedProps.themePrefix + "locked.svg" :
                "../images/copies/" + SharedProps.themePrefix + "unlocked.svg"
            checked: paletteTab.paletteLocked
            onClicked: {
                paletteTab.paletteLocked = !paletteTab.paletteLocked;
            }
        }
    }

    Row {
        id: undoRedoRow
        width: childrenRect.width
        height: SharedProps.buttonSize
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        layoutDirection: Qt.LeftToRight
        spacing: SharedProps.margins
        enabled: !paletteTab.paletteLocked

        SimpleButton {
            id: undoPaletteEditButton
            icon.source: "../images/copies/" + SharedProps.themePrefix + "edit-undo.svg"
            onClicked: {
                console.log("Undo palette edit") // TODO
                paletteTab.paletteNotSaved = true;
            }
        }

        SimpleButton {
            id: redoPaletteEditButton
            icon.source: "../images/copies/" + SharedProps.themePrefix + "edit-redo.svg"
            onClicked: {
                console.log("Redo palette edit") // TODO
                paletteTab.paletteNotSaved = true;
            }
        }
    }

    property list<Swatch> swatchComboBoxModel: []

    property PaletteObject testPalette: PaletteObject {
        title: "My Test Palette"
        columns: 12
        groups: [
            SwatchGroup {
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
                        swatchId: "01"
                        swatchName: "Color 01"
                        swatchColor: "#110011"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "02"
                        swatchName: "Color 02"
                        swatchColor: "#220022"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "03"
                        swatchName: "Color 03"
                        swatchColor: "#330033"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "04"
                        swatchName: "Color 04"
                        swatchColor: "#440044"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "05"
                        swatchName: "Color 05"
                        swatchColor: "#550055"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "06"
                        swatchName: "Color 06"
                        swatchColor: "#660066"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "07"
                        swatchName: "Color 07"
                        swatchColor: "#770077"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "08"
                        swatchName: "Color 08"
                        swatchColor: "#880088"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "09"
                        swatchName: "Color 09"
                        swatchColor: "#990099"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "010"
                        swatchName: "Color 010"
                        swatchColor: "#AA00AA"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "011"
                        swatchName: "Color 011"
                        swatchColor: "#BB00BB"
                        isSpot: false
                    },
                    Swatch {
                        swatchId: "012"
                        swatchName: "Color 012"
                        swatchColor: "#CC00CC"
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
