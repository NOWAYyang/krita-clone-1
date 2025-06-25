/* Krita - LayersPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"
import "../layerItems"

PopUpPanel {
    id: layersPanel
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    title: qsTr("Layers")
    sourceComponent: layersPanelComponent

    property Component layerComponent: Qt.createComponent("../layerItems/LayerItem.qml")
    property Component groupComponent: Qt.createComponent("../layerItems/GroupLayerItem.qml")
    property Component baseLayerComponent: Qt.createComponent("../layerItems/BaseLayerItem.qml")
    property Component colorOverlayMaskComponent: Qt.createComponent("../layerItems/ColorOverlayMaskItem.qml")

    Component.onCompleted: {
        panelItem.layerRepeater.model = panelItem.layerListModel; // qmllint disable missing-property
        // TODO select first Paint layer for now
        panelItem.layerListModel.selectCurrentLayer(panelItem.layerListModel.count - 2);
    }

    Component {
        id: layersPanelComponent

        Item {
            anchors.fill: parent

            property alias layerRepeater: layerRepeater
            property alias layerListModel: layerListModel

            BlendingModeBox { // TODO: update after refactoring BlendingModeBox with proper model...
                id: layerBlendingModes
                anchors.top: parent.top
                width: parent.width
                selectedBlendingMode: SharedProps.brushPresetBlendingMode

                onSelectedBlendingModeChanged: {
                    if(layerListModel && layerListModel.currentIndex > -1) {
                        layerListModel.get(layerListModel.currentIndex).blendingMode = selectedBlendingMode;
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
                    if(layerListModel && layerListModel.currentIndex > -1) {
                        layerListModel.get(layerListModel.currentIndex).layerOpacity = value;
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
                    pixelAligned: true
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
                            model: layerListModel

                            onVisibleChanged: {
                                if(layerListModel.currentIndex > -1) {
                                    layerListModel.positionLayerInView();
                                }
                            }
                        }

                        ObjectModel {
                            id: layerListModel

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
                                    layerBlendingModes.selectedBlendingMode = currentItem.blendingMode;
                                    layerBlendingModes.enabled = true;
                                    layerOpacitySlider.value = currentItem.layerOpacity;
                                    layerOpacitySlider.enabled = true;

                                } else {
                                    layerBlendingModes.enabled = false;
                                    layerOpacitySlider.enabled = false;
                                }
                            }

                            function setFoldedLayers(layerIndex) {
                                for(var i = layerIndex + 1; i < layerListModel.count; i++) {
                                    var layer = layerListModel.get(i);
                                    var parentLayer = layerListModel.get(layer.parentLayerIndex); // qmllint disable missing-property
                                    if(parentLayer &&
                                      (!parentLayer.showChildren || parentLayer.isHiddenChild)) {
                                        layer.isHiddenChild = true;
                                    } else {
                                        layer.isHiddenChild = false;
                                    }
                                }
                            }

                            function clearLayers() {
                                layerListModel.selectedLayers = [];
                                layerListModel.currentIndex = -1;
                                layerListModel.clear();
                            }

                            // hardcoded layer list to test
                            GroupLayerItem {
                                layerList: layerListModel
                                name: "Top Group"
                                isLayer: true // true for layer, false for mask
                                type: 1 // index of SharedProps.layerType or .layerMask depending on "isLayer"
                                treeLevel: 0 // 0 is root of the group tree
                                parentLayerIndex: -1 // index of direct parent layer in the listModel
                                layerVisible: true
                                locked: false
                                hasChildren: true
                                showChildren: true
                                alphaDisabled: false
                                passThrough: false
                                layerStyleEnabled: false
                                layerStyles: []
                                blendingMode: "Normal"
                                layerOpacity: 100
                            }

                            GroupLayerItem {
                                layerList: layerListModel
                                name: "Multiply Inner Group"
                                isLayer: true
                                type: 1
                                treeLevel: 1
                                parentLayerIndex: 0
                                layerVisible: true
                                locked: false
                                hasChildren: true
                                showChildren: true
                                alphaDisabled: false
                                passThrough: false
                                layerStyleEnabled: false
                                layerStyles: []
                                blendingMode: "Multiply"
                                layerOpacity: 50
                            }

                            LayerItem {
                                layerList: layerListModel
                                name: "top layer inside inner group"
                                isLayer: true
                                type: 0
                                treeLevel: 2
                                parentLayerIndex: 1
                                layerVisible: true
                                locked: false
                                hasChildren: false
                                showChildren: true
                                alphaDisabled: false
                                alphaLocked: false
                                layerStyleEnabled: false
                                layerStyles: []
                                blendingMode: "Normal"
                                layerOpacity: 100
                                colorOverlayMaskIndex: -1
                            }

                            LayerItem {
                                layerList: layerListModel
                                name: "Paint Layer 3"
                                isLayer: true
                                type: 0
                                treeLevel: 2
                                parentLayerIndex: 1
                                layerVisible: true
                                locked: false
                                hasChildren: true
                                showChildren: true
                                alphaDisabled: false
                                alphaLocked: false
                                layerStyleEnabled: true
                                layerStyles: ["dropShadow"]
                                blendingMode: "Normal"
                                layerOpacity: 100
                                colorOverlayMaskIndex: 4
                            }

                            ColorOverlayMaskItem {
                                layerList: layerListModel
                                name: "Color Overlay Mask"
                                isLayer: false
                                type: 2
                                treeLevel: 3
                                parentLayerIndex: 3
                                layerVisible: true
                                locked: false
                                maskColor: "#4080FF"
                            }

                            BaseLayerItem {
                                layerList: layerListModel
                                name: "Transparency Mask"
                                isLayer: false
                                type: 0
                                treeLevel: 3
                                parentLayerIndex: 3
                                layerVisible: true
                                locked: false
                            }

                            LayerItem {
                                layerList: layerListModel
                                name: "Paint Layer 2"
                                isLayer: true
                                type: 0
                                treeLevel: 1
                                parentLayerIndex: 0
                                layerVisible: true
                                locked: false
                                hasChildren: false
                                showChildren: true
                                alphaDisabled: false
                                alphaLocked: false
                                layerStyleEnabled: true
                                layerStyles: []
                                blendingMode: "Normal"
                                layerOpacity: 100
                                colorOverlayMaskIndex: -1
                            }

                            LayerItem {
                                layerList: layerListModel
                                name: "Paint Layer 1"
                                isLayer: true
                                type: 0
                                treeLevel: 0
                                parentLayerIndex: -1
                                layerVisible: true
                                locked: false
                                hasChildren: false
                                showChildren: true
                                alphaDisabled: false
                                alphaLocked: false
                                layerStyleEnabled: true
                                layerStyles: []
                                blendingMode: "Normal"
                                layerOpacity: 100
                                colorOverlayMaskIndex: -1
                            }

                            LayerItem {
                                layerList: layerListModel
                                name: "Background"
                                isLayer: true
                                type: 0
                                treeLevel: 0
                                parentLayerIndex: -1
                                layerVisible: true
                                locked: true
                                hasChildren: false
                                showChildren: true
                                alphaDisabled: false
                                alphaLocked: false
                                layerStyleEnabled: true
                                layerStyles: []
                                blendingMode: "Normal"
                                layerOpacity: 100
                                colorOverlayMaskIndex: -1
                            }
                        }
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

                LongPressMenuButton {
                    id: addLayerButton
                    icon.source: "../images/layerbox/" + SharedProps.themePrefix + "addlayer.svg"
                    menuComponent: Qt.createComponent("../buttonsMenu/AddLayerMenu.qml")
                    onSimpleClicked: {
                        console.log("Add layer"); // TODO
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

                SimpleMenuButton {
                    id: layerMenuButton
                    icon.source: "../images/newIcons/" + SharedProps.themePrefix + "kebabMenu.svg"
                    menuComponent: Qt.createComponent("../buttonsMenu/LayerMenu.qml")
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
}
