/* Krita - LayersPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: layersPanel
    anchors.top: topBar.bottom // qmllint disable unqualified
    anchors.bottom: parent.bottom
    title: qsTr("Layers")
    sourceComponent: layersPanelComponent

    property Component layerComponent: Qt.createComponent("../layerItems/LayerItem.qml")
    property Component groupComponent: Qt.createComponent("../layerItems/GroupLayerItem.qml")
    property Component baseLayerComponent: Qt.createComponent("../layerItems/BaseLayerItem.qml")
    property Component colorOverlayMaskComponent: Qt.createComponent("../layerItems/ColorOverlayMaskItem.qml")

    Component.onCompleted: {
        panelItem.layerList.clearLayers(); // qmllint disable missing-property
        populateLayers();
        // TODO select first Paint layer for now
        panelItem.layerList.selectCurrentLayer(layerListArray.length - 2); // qmllint disable missing-property
    }

    function populateLayers() {
        panelItem.layerRepeater.model = undefined; // qmllint disable missing-property
        for(var layerIndex in layerListArray) {
            var layerModel = layerListArray[layerIndex];
            var layer;
            if(layerModel.isLayer && layerModel.type === 0) {
                // Paint layer case
                layer = layerComponent.createObject(null, {
                    layerList: panelItem.layerList,
                    name: layerModel.name,
                    isLayer: layerModel.isLayer,
                    type: layerModel.type,
                    treeLevel: layerModel.treeLevel,
                    parentLayerIndex: layerModel.parentLayerIndex,
                    layerVisible: layerModel.layerVisible,
                    locked: layerModel.locked,
                    hasChildren: layerModel.hasChildren,
                    showChildren: layerModel.showChildren,

                    alphaDisabled: layerModel.alphaDisabled,
                    alphaLocked: layerModel.alphaLocked,
                    layerStyleEnabled: layerModel.layerStyleEnabled,
                    layerStyles: layerModel.layerStyles,
                    blendingMode: layerModel.blendingMode,
                    layerOpacity: layerModel.layerOpacity,
                    colorOverlayMaskIndex: layerModel.colorOverlayMaskIndex ? layerModel.colorOverlayMaskIndex : -1
                });
            } else if (layerModel.isLayer && layerModel.type === 1) {
                // Group layer case
                layer = groupComponent.createObject(null, {
                    layerList: panelItem.layerList,
                    name: layerModel.name,
                    isLayer: layerModel.isLayer,
                    type: layerModel.type,
                    treeLevel: layerModel.treeLevel,
                    parentLayerIndex: layerModel.parentLayerIndex,
                    layerVisible: layerModel.layerVisible,
                    locked: layerModel.locked,
                    hasChildren: layerModel.hasChildren,
                    showChildren: layerModel.showChildren,

                    alphaDisabled: layerModel.alphaDisabled,
                    passThrough: layerModel.passThrough,
                    layerStyleEnabled: layerModel.layerStyleEnabled,
                    layerStyles: layerModel.layerStyles,
                    blendingMode: layerModel.blendingMode,
                    layerOpacity: layerModel.layerOpacity
                });
            } else if (!layerModel.isLayer && layerModel.type === 0) {
                // Transparency mask case
                layer = baseLayerComponent.createObject(null, {
                    layerList: panelItem.layerList,
                    name: layerModel.name,
                    isLayer: layerModel.isLayer,
                    type: layerModel.type,
                    treeLevel: layerModel.treeLevel,
                    parentLayerIndex: layerModel.parentLayerIndex,
                    layerVisible: layerModel.layerVisible,
                    locked: layerModel.locked
                });
            }
            else if (!layerModel.isLayer && layerModel.type === 2) {
                // Color Overlay mask case
                layer = colorOverlayMaskComponent.createObject(null, {
                    layerList: panelItem.layerList,
                    name: layerModel.name,
                    isLayer: layerModel.isLayer,
                    type: layerModel.type,
                    treeLevel: layerModel.treeLevel,
                    parentLayerIndex: layerModel.parentLayerIndex,
                    layerVisible: layerModel.layerVisible,
                    locked: layerModel.locked,
                    maskColor: layerModel.maskColor
                });
            }
            panelItem.layerList.append(layer);
        }
        panelItem.layerRepeater.model = panelItem.layerList;
    }

    Component {
        id: layersPanelComponent

        Item {
            anchors.fill: parent

            property alias layerRepeater: layerRepeater
            property alias layerList: layerList

            SimpleComboBox { // TODO: replace with a more advanced dedicated combobox, with global shared model
                id: layerBlendingModes
                anchors.top: parent.top
                width: parent.width
                menuContent: ["Normal", "Addition", "Multiply", "Overlay", "Screen"]
                enabled: false
                menuIndex: -1
                onMenuIndexChanged: {
                    if(layerList && layerList.currentIndex > -1) {
                        layerList.get(layerList.currentIndex).blendingMode = menuIndex;
                    }
                }
            }

            TextSlider {
                id: layerOpacitySlider
                width: parent.width
                anchors.top: layerBlendingModes.bottom
                anchors.margins: SharedProps.smallMargins
                text: qsTr("Opacity: %1").arg(value)
                from: 0
                to: 100
                enabled: false
                value: 0
                onValueChanged: {
                    if(layerList && layerList.currentIndex > -1) {
                        layerList.get(layerList.currentIndex).layerOpacity = value;
                    }
                }
            }

            Rectangle {
                id: layerListBackground
                width: parent.width
                anchors.top: layerOpacitySlider.bottom
                anchors.bottom: bottomRow.top
                anchors.margins: SharedProps.smallMargins
                color: SharedProps.selectedPalette.alternateBase

                Flickable {
                    id: layerListFlickable
                    anchors.fill: parent
                    contentWidth: layerColumn.width
                    contentHeight: layerColumn.height
                    clip: true
                    flickableDirection: Flickable.VerticalFlick
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: layerColumn
                        width: layerListBackground.width
                        height: childrenRect.height

                        Repeater {
                            id: layerRepeater
                            width: parent.width
                            model: layerList

                            onVisibleChanged: {
                                if(layerList.currentIndex > -1) {
                                    layerList.positionLayerInView();
                                }
                            }
                        }

                        ObjectModel {
                            id: layerList

                            property var selectedLayers: []
                            property int currentIndex: -1

                            function positionLayerInView() {
                                var layer = layerRepeater.itemAt(currentIndex);
                                var minY = layer.y - layerListFlickable.height + layer.height;
                                if(layerListFlickable.contentY > layer.y) {
                                    layerListFlickable.contentY = layer.y;
                                } else if(layerListFlickable.contentY < minY) {
                                    layerListFlickable.contentY = minY;
                                }
                            }

                            function selectCurrentLayer(layerIndex) {
                                var listLength = selectedLayers.length;
                                for(var i = 0; i < listLength; i++) {
                                    selectedLayers[0].deselectLayer();
                                }
                                currentIndex = layerIndex;
                                var currentItem = layerRepeater.itemAt(currentIndex);
                                currentItem.selectCurrentLayer();
                                positionLayerInView();
                                // set layerBlendingModes and layerOpacitySlider values
                                if(currentItem.isLayer) {
                                    layerBlendingModes.menuIndex = currentItem.blendingMode;
                                    layerBlendingModes.enabled = true;
                                    layerOpacitySlider.value = currentItem.layerOpacity;
                                    layerOpacitySlider.enabled = true;

                                } else {
                                    layerBlendingModes.enabled = false;
                                    layerOpacitySlider.enabled = false;
                                }
                            }

                            function setFoldedLayers(layerIndex) {
                                for(var i = layerIndex + 1; i < layerList.count; i++) {
                                    var layer = layerList.get(i);
                                    var parentLayer = layerList.get(layer.parentLayerIndex); // qmllint disable missing-property
                                    if(parentLayer &&
                                      (!parentLayer.showChildren || parentLayer.isHiddenChild)) {
                                        layer.isHiddenChild = true;
                                    } else {
                                        layer.isHiddenChild = false;
                                    }
                                }
                            }

                            function clearLayers() {
                                layerList.selectedLayers = [];
                                layerList.currentIndex = -1;
                                layerList.clear();
                            }
                        }
                    }
                }
            }

            PopUpMenuPanel {
                id: addLayerMenu
                parent: addLayerButton
                menuFunctions: {
                    "paintLayer": function() {
                        console.log("Add Paint Layer");
                    },
                    "groupLayer": function() {
                        console.log("Add Group Layer");
                    },
                    "cloneLayer": function() {
                        console.log("Add Clone Layer");
                    },
                    "vectorLayer": function() {
                        console.log("Add Vector Layer");
                    },
                    "filterLayer": function() {
                        console.log("Add Filter Layer"); },
                    "fillLayer": function() {
                        console.log("Add Fill Layer");
                    },
                    "fileLayer": function() {
                        console.log("Add File Layer");
                    },
                    "transparencyMask": function() {
                        console.log("Add Transparency Mask");
                    },
                    "filterMask": function() {
                        console.log("Add Filter Mask");
                    },
                    "colorOverlayMask": function() {
                        console.log("Add Color Overlay Mask");
                    },
                    "colorizeMask": function() {
                        console.log("Add Colorize Mask");
                    },
                    "transformMask": function() {
                        console.log("Add Transform Mask");
                    },
                    "localSelection": function() {
                        console.log("Add Local Selection");
                    }
                }
                menuModel: ListModel {
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Paint Layer")
                        trigger: "paintLayer"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Group Layer")
                        trigger: "groupLayer"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Clone Layer")
                        trigger: "cloneLayer"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Vector Layer")
                        trigger: "vectorLayer"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Filter Layer")
                        trigger: "filterLayer"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Fill Layer")
                        trigger: "fillLayer"
                    }
                    ListElement {
                        hasSpacer: true
                        text: qsTr("Add File Layer")
                        trigger: "fileLayer"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Transparency Mask")
                        trigger: "transparencyMask"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Filter Mask")
                        trigger: "filterMask"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Color Overlay Mask")
                        trigger: "colorOverlayMask"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Colorize Mask")
                        trigger: "colorizeMask"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Transform Mask")
                        trigger: "transformMask"
                    }
                    ListElement {
                        hasSpacer: false
                        text: qsTr("Add Local Selection")
                        trigger: "localSelection"
                    }
                }
            }

            Row {
                id: bottomRow
                width: parent.width - SharedProps.buttonSize - spacing
                height: SharedProps.buttonSize
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                spacing: SharedProps.smallMargins

                LongPressButton {
                    id: addLayerButton
                    icon.source: "../images/layerbox/" + SharedProps.themePrefix + "addlayer.svg"
                    onClicked: {
                        console.log("Add layer"); // TODO
                    }
                    onLongPressed: {
                        console.log("Show layer and mask list menu");
                        addLayerMenu.showMenu();
                    }
                }

                SimpleButton {
                    id: duplicateLayerButton
                    icon.source: "../images/layerbox/" + SharedProps.themePrefix + "duplicatelayer.svg"
                    onClicked: {
                        console.log("Duplicate selected layers"); // TODO
                    }
                }

                SimpleButton {
                    id: moveLayerDownButton
                    icon.source: "../images/layerbox/" + SharedProps.themePrefix + "arrowdown.svg"
                    onClicked: {
                        console.log("Move selected layers down"); // TODO
                    }
                }

                SimpleButton {
                    id: moveLayerUpButton
                    icon.source: "../images/layerbox/" + SharedProps.themePrefix + "arrowup.svg"
                    onClicked: {
                        console.log("Move selected layers up"); // TODO
                    }
                }

                SimpleButton {
                    id: layerPropertiesButton
                    icon.source: "../images/layerbox/" + SharedProps.themePrefix + "properties.svg"
                    onClicked: {
                        console.log("Open current layer properties"); // TODO
                    }
                }
            }

            SimpleButton {
                id: deleteLayerButton
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                icon.source: "../images/layerbox/" + SharedProps.themePrefix + "deletelayer.svg"
                onClicked: {
                    console.log("Delete selected layers"); // TODO
                }
            }
        }
    }

    property var layerListArray: [
        {
            "name": "Top Group",
            "isLayer": true,  // true for layer, false for mask
            "type": 1,  // index of SharedProps.layerType or .layerMask depending on "isLayer"
            "treeLevel": 0, // 0 is root of the group tree
            "parentLayerIndex": -1, // index of direct parent layer in the listModel
            "layerVisible": true,
            "hasChildren": true,
            "showChildren": true,
            "locked": false,
            "alphaDisabled": false,
            "passThrough": false,
            "layerStyleEnabled": false,
            "layerStyles": [],
            "blendingMode": 0, // index of "blendingMode" array in layerBlendingModes
            "layerOpacity": 100
        },
        {
            "name": "Multiply Inner Group",
            "isLayer": true,
            "type": 1,
            "treeLevel": 1,
            "parentLayerIndex": 0,
            "layerVisible": true,
            "hasChildren": true,
            "showChildren": true,
            "locked": false,
            "alphaDisabled": false,
            "passThrough": false,
            "layerStyleEnabled": false,
            "layerStyles": [],
            "blendingMode": 2,
            "layerOpacity": 50
        },
        {
            "name": "top layer inside inner group", // long name to test display
            "isLayer": true,
            "type": 0,
            "treeLevel": 2,
            "parentLayerIndex": 1,
            "layerVisible": true,
            "hasChildren": false,
            "showChildren": true,
            "locked": false,
            "alphaDisabled": false,
            "alphaLocked": false,
            "layerStyleEnabled": false,
            "layerStyles": [],
            "blendingMode": 0,
            "layerOpacity": 100
        },
        {
            "name": "Paint Layer 3",
            "isLayer": true,
            "type": 0,
            "treeLevel": 2,
            "parentLayerIndex": 1,
            "layerVisible": true,
            "hasChildren": true,
            "showChildren": true,
            "locked": false,
            "alphaDisabled": false,
            "alphaLocked": false,
            "layerStyleEnabled": true,
            "layerStyles": ["dropShadow"],
            "blendingMode": 0,
            "layerOpacity": 100,
            "colorOverlayMaskIndex": 4
        },
        {
            "name": "Color Overlay Mask",
            "isLayer": false,
            "type": 2,
            "treeLevel": 3,
            "parentLayerIndex": 3,
            "layerVisible": true,
            "locked": false,
            "maskColor": "#4080FF"
        },
        {
            "name": "Transparency Mask",
            "isLayer": false,
            "type": 0,
            "treeLevel": 3,
            "parentLayerIndex": 3,
            "layerVisible": true,
            "locked": false
        },
        {
            "name": "Paint Layer 2",
            "isLayer": true,
            "type": 0,
            "treeLevel": 1,
            "parentLayerIndex": 0,
            "layerVisible": true,
            "hasChildren": false,
            "showChildren": true,
            "locked": false,
            "alphaDisabled": false,
            "alphaLocked": false,
            "layerStyleEnabled": false,
            "layerStyles": [],
            "blendingMode": 0,
            "layerOpacity": 100
        },
        {
            "name": "Paint Layer 1",
            "isLayer": true,
            "type": 0,
            "treeLevel": 0,
            "parentLayerIndex": -1,
            "layerVisible": true,
            "hasChildren": false,
            "showChildren": true,
            "locked": false,
            "alphaDisabled": false,
            "alphaLocked": false,
            "layerStyleEnabled": false,
            "layerStyles": [],
            "blendingMode": 0,
            "layerOpacity": 100
        },
        {
            "name": "Background",
            "isLayer": true,
            "type": 0,
            "treeLevel": 0,
            "parentLayerIndex": -1,
            "layerVisible": true,
            "hasChildren": false,
            "showChildren": true,
            "locked": true,
            "alphaDisabled": false,
            "alphaLocked": false,
            "layerStyleEnabled": false,
            "layerStyles": [],
            "blendingMode": 0,
            "layerOpacity": 100
        }
    ]
}
