/* Krita - LayerPropertiesPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

PopUpPanel {
    id: layerPropertiesPanel
    title: currentLayer.isLayer ? qsTr("Layer properties") : qsTr("Mask properties") // qmllint disable missing-property
    sourceComponent: layerPropertiesPanelComponent
    visible: true
    isChildPanel: true

    property Item currentLayer: layersPanel.panelItem.layerListModel.currentLayer // qmllint disable unqualified

    Component {
        id: layerPropertiesPanelComponent
        Flickable {
            contentWidth: parent.width
            contentHeight: propsColumn.height
            pixelAligned: true
            clip: true
            flickableDirection: Flickable.VerticalFlick

            Column {
                id: propsColumn
                width: parent.width
                height: childrenRect.height
                spacing: SharedProps.margins

                SimpleTextField {
                    id: nameField
                    width: parent.width
                    text: layerPropertiesPanel.currentLayer.name // qmllint disable missing-property
                    //: Name: value
                    textLabel: qsTr("Name: %1").arg(text)
                    dialogTitle: qsTr("Enter layer name")
                    placeholder: qsTr("name")
                    // RegExp: any non-whitespace character first (^\\S) and any other character after (.*)
                    inputRexExp: "^\\S.*"

                    Binding {
                        target: layerPropertiesPanel
                        property: "currentLayer.name"
                        value: nameField.text
                    }
                }

                TextSlider {
                    id: layerOpacitySlider
                    visible: layerPropertiesPanel.currentLayer.layerOpacity != undefined // qmllint disable missing-property
                    width: parent.width
                    text: qsTr("Opacity: %1").arg(value)
                    from: 0
                    to: 100
                    value: 0
                    Binding {
                        target: layerOpacitySlider
                        property: "value"
                        value: layerPropertiesPanel.currentLayer.layerOpacity // qmllint disable missing-property
                        when: layerOpacitySlider.visible
                    }
                    onValueChanged: {
                        layerPropertiesPanel.currentLayer.layerOpacity = value;
                    }
                }

                BlendingModeBox {
                    id: layerBlendingModes
                    visible: layerPropertiesPanel.currentLayer.blendingMode != undefined // qmllint disable missing-property
                    width: parent.width
                    selectedBlendingMode: "Normal"
                    Binding {
                        target: layerBlendingModes
                        property: "selectedBlendingMode"
                        value: layerPropertiesPanel.currentLayer.blendingMode // qmllint disable missing-property
                        when: layerBlendingModes.visible
                    }

                    onSelectedBlendingModeChanged: {
                        layerPropertiesPanel.currentLayer.blendingMode = selectedBlendingMode;
                    }
                }

                DefaultLabel {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Color space: %1").arg(layerColorSpace)
                    // TODO: get info from actual layer properties...
                    property string layerColorSpace: "RGB/Alpha (8-bit integer/channel)"
                }

                DefaultLabel {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Profile: %1").arg(layerColorProfile)
                    // TODO: get info from actual layer properties...
                    property string layerColorProfile: "sRGB-elle-V2-srgbtrc.icc"
                }

                DefaultLabel {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Dimensions: %1").arg(layerDimensions)
                    // TODO: get info from actual layer properties...
                    property string layerDimensions: "(0, 0), (512, 512)"
                }

                DefaultLabel {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Color label:")
                }

                Row {
                    id: colorButtonsRow
                    width: childrenRect.width
                    height: SharedProps.buttonSize
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 0

                    property int selectedIndex: layerPropertiesPanel.currentLayer.colorLabelIndex // qmllint disable missing-property
                    onSelectedIndexChanged: {
                        layerPropertiesPanel.currentLayer.colorLabelIndex = selectedIndex;
                    }

                    Repeater {
                        model: SharedProps.colorLabels
                        delegate: Rectangle {
                            id: colorButton
                            required property int index
                            required property color modelData
                            width: SharedProps.buttonSize
                            height: SharedProps.buttonSize

                            color: buttonClick.pressed ? SharedProps.selectedPalette.accent :
                                (index === colorButtonsRow.selectedIndex ? modelData : "transparent")

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: SharedProps.smallMargins
                                border.color: SharedProps.selectedPalette.accent
                                border.width: SharedProps.defaultBorderWidth * 2
                                color: colorButton.modelData
                            }

                            MouseArea {
                                id: buttonClick
                                anchors.fill: parent
                                onClicked: colorButtonsRow.selectedIndex = colorButton.index
                            }
                        }
                    }
                }

                LineSpacer {}

                DefaultLabel {
                    width: parent.width
                    text: qsTr("Properties")
                }

                Row {
                    id: visibleRow
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    LayerItemButton {
                        id: visibleButton
                        opacity: checked ? 1 : 0.5
                        icon.source: checked ?
                            "../images/copies/" + SharedProps.themePrefix + "visible.svg" :
                            "../images/copies/" + SharedProps.themePrefix + "novisible.svg"
                        Binding {
                            target: visibleButton
                            property: "checked"
                            value: layerPropertiesPanel.currentLayer.layerVisible // qmllint disable missing-property
                        }
                        onCheckedChanged: {
                            layerPropertiesPanel.currentLayer.layerVisible = checked;
                        }
                    }

                    DefaultLabel {
                        width: parent.width - visibleButton.width - SharedProps.margins
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: visibleButton.checked ? qsTr("Visible") : qsTr("Not Visible")
                    }
                }

                Row {
                    id: lockedRow
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    LayerItemButton {
                        id: lockedButton
                        opacity: checked ? 1 : 0.5
                        icon.source: checked ?
                            "../images/copies/" + SharedProps.themePrefix + "layer-locked.svg" :
                            "../images/copies/" + SharedProps.themePrefix + "layer-unlocked.svg"
                        Binding {
                            target: lockedButton
                            property: "checked"
                            value: layerPropertiesPanel.currentLayer.locked // qmllint disable missing-property
                        }
                        onCheckedChanged: {
                            layerPropertiesPanel.currentLayer.locked = checked;
                        }
                    }

                    DefaultLabel {
                        width: parent.width - visibleButton.width - SharedProps.margins
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: lockedButton.checked ? qsTr("Locked") : qsTr("Unlocked")
                    }
                }

                Row {
                    id: layerStyleRow
                    // qmllint disable missing-property
                    visible: (layerPropertiesPanel.currentLayer.layerStyles != undefined &&
                                layerPropertiesPanel.currentLayer.layerStyles.length > 0)
                    // qmllint enable missing-property
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    LayerItemButton {
                        id: layerStyleButton
                        height: parent.height
                        opacity: checked ? 1 : 0.5
                        icon.source: checked ?
                            "../images/copies/" + SharedProps.themePrefix + "layer-style-enabled.svg" :
                            "../images/copies/" + SharedProps.themePrefix + "layer-style-disabled.svg"
                        Binding {
                            target: layerStyleButton
                            property: "checked"
                            value: layerPropertiesPanel.currentLayer.layerStyleEnabled // qmllint disable missing-property
                        }
                        onCheckedChanged: {
                            layerPropertiesPanel.currentLayer.layerStyleEnabled = checked;
                        }
                    }

                    DefaultLabel {
                        width: parent.width - visibleButton.width - SharedProps.margins
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: layerStyleButton.checked ? qsTr("Layer Style Enabled") : qsTr("Layer Style Disabled")
                    }
                }

                Row {
                    id: inheritAlphaRow
                    visible: layerPropertiesPanel.currentLayer.alphaDisabled != undefined // qmllint disable missing-property
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    LayerItemButton {
                        id: alphaDisabledButton
                        height: parent.height
                        opacity: checked ? 1 : 0.5
                        icon.source: checked ?
                            "../images/copies/" + SharedProps.themePrefix + "transparency-disabled.svg" :
                            "../images/copies/" + SharedProps.themePrefix + "transparency-enabled.svg"
                        Binding {
                            target: alphaDisabledButton
                            property: "checked"
                            value: !layerPropertiesPanel.currentLayer.channelList.channelActive[3] // qmllint disable missing-property
                        }
                        onCheckedChanged: {
                            layerPropertiesPanel.currentLayer.channelList.channelActive[3] = !checked; // qmllint disable missing-property
                        }
                    }

                    DefaultLabel {
                        width: parent.width - visibleButton.width - SharedProps.margins
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: alphaDisabledButton.checked ? qsTr("Inherit Alpha Enabled") : qsTr("Inherit Alpha Disabled")
                    }
                }

                Row {
                    id: alphaLockedRow
                    visible: layerPropertiesPanel.currentLayer.alphaLocked != undefined // qmllint disable missing-property
                    width: parent.width
                    height: SharedProps.buttonSize
                    spacing: SharedProps.margins

                    LayerItemButton {
                        id: alphaLockButton
                        height: parent.height
                        opacity: checked ? 1 : 0.5
                        icon.source: checked ?
                            "../images/copies/" + SharedProps.themePrefix + "bar-transparency-locked.svg" :
                            "../images/copies/" + SharedProps.themePrefix + "bar-transparency-unlocked.svg"
                        Binding {
                            target: alphaLockButton
                            property: "checked"
                            value: layerPropertiesPanel.currentLayer.alphaLocked // qmllint disable missing-property
                        }
                        onCheckedChanged: {
                            layerPropertiesPanel.currentLayer.alphaLocked = checked;
                        }
                    }

                    DefaultLabel {
                        width: parent.width - visibleButton.width - SharedProps.margins
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: alphaLockButton.checked ? qsTr("Alpha Locked") : qsTr("Alpha Unlocked")
                    }
                }

                LineSpacer {
                    visible: layerPropertiesPanel.currentLayer.isLayer // qmllint disable missing-property
                }

                DefaultLabel {
                    id: activeChannelsLabel
                    visible: layerPropertiesPanel.currentLayer.isLayer // qmllint disable missing-property
                    width: parent.width
                    text: qsTr("Active Channels")
                }

                // TODO: refactor with not-hardcoded channels of the layer/mask Color Space
                Repeater {
                    id: channelRepeater
                    width: parent.width
                    height: childrenRect.height
                    model: activeChannelsLabel.visible ? 4 : 0

                    delegate: Row {
                        id: channelRow
                        required property int index
                        width: parent.width
                        height: SharedProps.buttonSize
                        spacing: SharedProps.margins

                        SimpleCheckBox {
                            id: channelCheck
                            checked: layerPropertiesPanel.currentLayer.channelList.channelActive[channelRow.index] // qmllint disable missing-property
                            onCheckedChanged: {
                                layerPropertiesPanel.currentLayer.channelList.channelActive[channelRow.index] = checked; // qmllint disable missing-property
                            }
                        }

                        DefaultLabel {
                            width: parent.width - channelCheck.width - SharedProps.margins
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignLeft
                            text: layerPropertiesPanel.currentLayer.channelList.channelNames[channelRow.index] // qmllint disable missing-property

                        }
                    }
                }
            }
        }
    }
}


