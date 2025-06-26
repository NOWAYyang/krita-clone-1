/* Krita - BaseLayerItem.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

Item {
    id: layerItem
    width: parent ? parent.width : 0
    height: isHiddenChild ? 0 : layerItemHeight
    visible: !isHiddenChild
    state: "isNotCurrentLayer"

    property ObjectModel layerList: null

    property string name: ""
    // layer is true, mask is false
    property bool isLayer: true
    // layer/mask type as stored in SharedProps layerType and layerMask arrays
    property int type: 0
    // used for tree indentation
    property int treeLevel: 0
    // used to show/hide according to parent's showChildren value
    property int parentLayerIndex: -1
    // common button properties for all kinds of layer/masks
    property bool layerVisible: true
    property bool locked: false

    // set to true when the layer checkbox is checked
    property bool selected: false
    // set to true when parent group/layer has "showChildren: false""
    property bool isHiddenChild: false
    property bool hasChildren: false
    property bool showChildren: false
    // use a bool to avoid needing 4 states with 2 mostly duplicates...
    property int layerItemHeight: 0
    // color label index
    property int colorLabelIndex: 0

    property bool isCurrentLayer: false

    readonly property alias thumbnail: thumbnail.source

    property alias layerPropsButtons: layerPropsButtons.sourceComponent

    // temporary hardcoded active channels list
    property QtObject channelList: QtObject {
        property list<string> channelNames: [
            qsTr("Blue"), qsTr("Green"), qsTr("Red"), qsTr("Alpha")
        ]

        property list<bool> channelActive: [
            true, true, true, true
        ]
    }


    signal selectCurrentLayer()
    onSelectCurrentLayer: {
        isCurrentLayer = true;
        selectLayer();
    }

    signal selectLayer()
    onSelectLayer: {
        selected = true;
        selectedCheckBox.checked = true;
        // add layer index to selectedLayers list
        layerList.selectedLayers.push(this); // qmllint disable missing-property
    }

    signal deselectLayer()
    onDeselectLayer: {
        isCurrentLayer = false;
        selected = false;
        selectedCheckBox.checked = false;
        // remove layer index from selectedLayers list
        var layerIndexInList = layerList.selectedLayers.indexOf(this); // qmllint disable missing-property
        if(layerIndexInList > -1) {
            layerList.selectedLayers.splice(layerIndexInList, 1);
        }
    }

    states: [
        State {
            name: "isCurrentLayer"
            when: layerItem.isCurrentLayer
            PropertyChanges {
                layerItem {
                    layerItemHeight: (SharedProps.buttonSize + SharedProps.smallMargins) * 2
                }
                selectionHighlight {
                    visible: true
                }
                selectedCheckBox {
                    enabled: false
                }
                layerNameLabel {
                    color: SharedProps.selectedPalette.highlightedText
                    font.bold: true
                }
                layerPropsButtonsArea {
                    height: SharedProps.buttonSize
                    anchors.bottomMargin: SharedProps.smallMargins
                }
            }
            AnchorChanges {
                target: layerNameLabel
                anchors.top: undefined
                anchors.verticalCenter: leftButtons.verticalCenter // qmllint disable incompatible-type
            }
            AnchorChanges {
                target: layerPropsButtonsArea
                anchors.left: layerPropsButtonsArea.parent.left // qmllint disable incompatible-type
            }
        },
        State {
            name: "isNotCurrentLayer"
            when: !layerItem.isCurrentLayer
            PropertyChanges {
                layerItem {
                    layerItemHeight: SharedProps.buttonSize + 2 * SharedProps.smallMargins
                }
                selectionHighlight {
                    visible: false
                }
                selectedCheckBox {
                    enabled: true
                }
                layerNameLabel {
                    color: SharedProps.selectedPalette.text
                    font.bold: false
                }
                layerPropsButtonsArea {
                    height: Math.floor(SharedProps.buttonSize * 0.5) + SharedProps.smallMargins
                    anchors.bottomMargin: 0
                }
            }
            AnchorChanges {
                target: layerNameLabel
                anchors.top: layerItem.top // qmllint disable incompatible-type
                anchors.verticalCenter: undefined
            }
            AnchorChanges {
                target: layerPropsButtonsArea
                anchors.left: layerNameLabel.left // qmllint disable incompatible-type
            }
        }
    ]

    MouseArea {
        anchors.fill: parent
        onClicked: {
            layerItem.layerList.selectCurrentLayer(layerItem.ObjectModel.index); // qmllint disable missing-property
        }
    }

    Rectangle {
        id: colorLabel
        anchors.fill: parent
        color: SharedProps.colorLabels[layerItem.colorLabelIndex]
        opacity: 0.4
    }

    Rectangle {
        id: selectionHighlight
        anchors.fill: parent
        anchors.bottomMargin: layerItem.colorLabelIndex != 0 ? parent.height * 0.5 : 0
        color: SharedProps.selectedPalette.highlight
    }

    Row {
        id: leftButtons
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: SharedProps.smallMargins
        height: SharedProps.buttonSize
        width: childrenRect.width

        LayerItemButton {
            id: visibleButton
            opacity: checked ? 1 : 0.5
            icon.source: checked ?
                "../images/copies/" + SharedProps.themePrefix + "visible.svg" :
                "../images/copies/" + SharedProps.themePrefix + "novisible.svg"
            Binding {
                target: visibleButton
                property: "checked"
                value: layerItem.layerVisible
            }
            onCheckedChanged: {
                layerItem.layerVisible = checked;
            }
        }

        SimpleCheckBox {
            id: selectedCheckBox
            opacity: layerItem.layerVisible ? 1 : 0.5
            onClicked: {
                if(checked) {
                    layerItem.selectLayer();
                } else {
                    layerItem.deselectLayer();
                }
            }
        }

        Repeater {
            id: treeBranchesRepeater
            model: layerItem.treeLevel
            readonly property int branchWidth: SharedProps.buttonSize * 0.5
            delegate: Item {
                id: branchItem
                width: treeBranchesRepeater.branchWidth
                height: SharedProps.buttonSize
                required property int index

                property bool fullVerticalLine: {
                    // Check in next layers if there is one with same treeLevel before lower treeLevel
                    if(layerItem.layerList) {
                        for(var i = layerItem.ObjectModel.index + 1; i < layerItem.layerList.count; i++) {
                            if(layerItem.layerList.get(i).treeLevel < branchItem.index + 1) { // qmllint disable missing-property
                                return false;
                            } else if(layerItem.layerList.get(i).treeLevel === branchItem.index + 1) {
                                return true;
                            }
                        }
                        return false;
                    } else {
                        return false;
                    }
                }

                Rectangle {
                    id: verticalLine
                    width: 1
                    color: SharedProps.selectedPalette.text
                    height: branchItem.fullVerticalLine ? layerItem.height :
                        horizontalLine.y + SharedProps.smallMargins
                    anchors.top: parent.top
                    anchors.topMargin: -SharedProps.smallMargins
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: branchItem.index === layerItem.treeLevel - 1 || branchItem.fullVerticalLine
                }
                Rectangle {
                    id: horizontalLine
                    height: 1
                    color: SharedProps.selectedPalette.text
                    width: parent.width * 0.5
                    anchors.left: verticalLine.left
                    y: SharedProps.buttonSize * 0.5
                    visible: branchItem.index === layerItem.treeLevel - 1
                }
            }
        }

        Image {
            id: thumbnail
            opacity: layerItem.layerVisible ? 1 : 0.5
            width: SharedProps.buttonSize
            height: width
            fillMode: Image.PreserveAspectFit
            source: "../images/krita-3-bundle-preview.png" // TODO actual thumbnail source...
        }

        LayerItemButton {
            id: showChildrenButton
            opacity: layerItem.layerVisible ? 1 : 0.5
            enabled: layerItem.isLayer ? layerItem.hasChildren : false
            checked: layerItem.isLayer ? layerItem.showChildren : false
            onClicked: {
                layerItem.showChildren = !layerItem.showChildren;
                layerItem.layerList.setFoldedLayers(layerItem.ObjectModel.index); // qmllint disable missing-property
            }

            Image {
                id: layerTypeIcon
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                sourceSize.height: parent.height * 0.5
                source: "../images/layers/" + SharedProps.themePrefix + (layerItem.isLayer ?
                    SharedProps.layerTypeIcons[layerItem.type] :
                    SharedProps.maskTypeIcons[layerItem.type])
            }

            Image {
                id: showChildrenIcon
                visible: showChildrenButton.enabled
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                sourceSize.height: layerTypeIcon.height
                source: "../images/copies/" + SharedProps.themePrefix + "arrowdown.svg"
                rotation: showChildrenButton.checked ? 0 : -90
            }
        }
    }

    DefaultLabel {
        id: layerNameLabel
        text: layerItem.name
        opacity: layerItem.layerVisible ? 1 : 0.5
        anchors.left: leftButtons.right
        anchors.right: parent.right
        anchors.topMargin: SharedProps.smallMargins
        horizontalAlignment: Text.AlignLeft
        fontSizeMode: Text.VerticalFit
    }

    Item {
        id: layerPropsButtonsArea
        clip: true
        anchors.right: parent.right
        anchors.left: parent.left
        anchors.bottom: parent.bottom

        Loader {
            id: layerPropsButtons
            anchors.fill: parent
            sourceComponent: defaultButtonsComponent
        }
    }

    Component {
        id: defaultButtonsComponent
        Row {
            layoutDirection: Qt.RightToLeft

            Item {
                id: spacer
                width: 2 * SharedProps.buttonSize
                height: parent.height
            }
            LayerItemButton {
                id: lockedButton
                height: parent.height
                opacity: checked ? 1 : 0.5
                icon.source: checked ?
                    "../images/copies/" + SharedProps.themePrefix + "layer-locked.svg" :
                    "../images/copies/" + SharedProps.themePrefix + "layer-unlocked.svg"
                Binding {
                    target: lockedButton
                    property: "checked"
                    value: layerItem.locked
                }
                onCheckedChanged: {
                    layerItem.locked = checked;
                }
            }
        }
    }
}
