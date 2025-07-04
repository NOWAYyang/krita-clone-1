/* Krita - ColorSamplerToolOptions.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
pragma ComponentBehavior: Bound
import QtQuick
import "../../coreQML"

Item {
    id: colorSamplerToolOptions
    width: parent.width
    height: childrenRect.height

    Column {
        id: optionsColumn
        width: parent.width
        height: childrenRect.height
        spacing: SharedProps.margins

        property int halfWidth: (width - SharedProps.margins) * 0.5

        Row {
            id: samplerModeContainer
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            TabIconBar {
                id: modeBar
                width: tabIconList.length * SharedProps.buttonSize + SharedProps.smallMargins
                buttonWidth: SharedProps.buttonSize
                spacing: SharedProps.smallMargins
                currentIndex: SharedProps.colorSamplerToolOptions.sampleMode // qmllint disable missing-property

                function setIndex(_index) {
                    SharedProps.colorSamplerToolOptions.sampleMode = _index;
                }

                tabIconList: [
                    "../images/newIcons/" + SharedProps.themePrefix + "sample-layer.svg",
                    "../images/newIcons/" + SharedProps.themePrefix + "sample-all.svg",
                ]
            }

            DefaultLabel {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - modeBar.width - SharedProps.margins
                horizontalAlignment: Text.AlignLeft
                text: modeBar.currentIndex === 0 ? qsTr("Sample Current Layer") :
                    qsTr("Sample All Visible Layers")
            }
        }

        Row {
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            SimpleCheckBox {
                id: updateColorCheck
                checked: SharedProps.colorSamplerToolOptions.updateColor // qmllint disable missing-property

                function setChecked(_checked) {
                    SharedProps.colorSamplerToolOptions.updateColor = _checked;
                }
            }

            DefaultLabel {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - updateColorCheck.width - SharedProps.margins
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Update selected color")
            }
        }

        Row {
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            SimpleCheckBox {
                id: addToPaletteCheck
                checked: SharedProps.colorSamplerToolOptions.addToPalette // qmllint disable missing-property

                function setChecked(_checked) {
                    SharedProps.colorSamplerToolOptions.addToPalette = _checked;
                }
            }

            DefaultLabel {
                id: addToPaletteLabel
                anchors.verticalCenter: parent.verticalCenter
                width: optionsColumn.halfWidth - addToPaletteCheck.width - SharedProps.margins
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Add to palette:")
            }

            SimpleComboBox {
                id: paletteSelector
                width: optionsColumn.halfWidth
                menuContent: SharedProps.paletteNameList
                currentIndex: SharedProps.colorSamplerToolOptions.selectedPaletteIndex // qmllint disable missing-property

                function setIndex(_index) {
                    if(_index >= 0 && _index < menuContent.length) {
                        SharedProps.colorSamplerToolOptions.selectedPaletteIndex = _index;
                    } else {
                        SharedProps.colorSamplerToolOptions.selectedPaletteIndex = 0;
                    }
                }
            }
        }

        LineSpacer {}

        TextSlider {
            id: radiusSlider
            width: parent.width
            text: qsTr("Radius: %1 px").arg(value)
            from: 1
            to: 100
            enabled: true
            value: SharedProps.colorSamplerToolOptions.radius // qmllint disable missing-property

            onPressedChanged: {
                if(!pressed) {
                    SharedProps.colorSamplerToolOptions.radius = value;
                    console.log("Set color picker radius value: " + value);
                }
            }
        }

        TextSlider {
            id: blendSlider
            width: parent.width
            text: qsTr("Blend: %1%").arg(value)
            from: 0
            to: 100
            enabled: true
            value: SharedProps.colorSamplerToolOptions.blend // qmllint disable missing-property

            onPressedChanged: {
                if(!pressed) {
                    SharedProps.colorSamplerToolOptions.blend = value;
                    console.log("Set color picker Blend value: " + value + "%");
                }
            }
        }

        LineSpacer {}

        Row {
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            DefaultLabel {
                width: optionsColumn.halfWidth
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Sampled color:")
            }

            Rectangle {
                id: lastPickedColorPreview
                width: optionsColumn.halfWidth
                height: SharedProps.buttonSize
                radius: SharedProps.defaultRadius
                border.width: SharedProps.defaultBorderWidth
                border.color: SharedProps.selectedPalette.accent
                color: SharedProps.colorSamplerToolOptions.pickedColor // qmllint disable missing-property
            }
        }

        Rectangle {
            id: colorInfoBg
            width: parent.width
            height: colorInfo.height
            color: SharedProps.selectedPalette.alternateBase

            // TODO: refactor for any-color-model color-managed colors...
            Row {
                id: colorInfo
                width: parent.width
                height: childrenRect.height
                anchors.centerIn: parent
                spacing: -SharedProps.defaultBorderWidth

                Column {
                    id: channelColumn
                    width: parent.width * 0.5
                    height: childrenRect.height

                    Rectangle {
                        width: parent.width
                        height: SharedProps.labelHeight
                        border.width: SharedProps.defaultBorderWidth
                        border.color: SharedProps.selectedPalette.accent
                        color: SharedProps.selectedPalette.base

                        DefaultLabel {
                            width: parent.width - SharedProps.margins * 2
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Channel")
                        }
                    }

                    DefaultLabel {
                        width: parent.width - SharedProps.margins * 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Red")
                    }

                    DefaultLabel {
                        width: parent.width - SharedProps.margins * 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Green")
                    }

                    DefaultLabel {
                        width: parent.width - SharedProps.margins * 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Blue")
                    }

                    DefaultLabel {
                        width: parent.width - SharedProps.margins * 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Alpha")
                    }
                }

                Column {
                    id: valueColumn
                    width: channelColumn.width + SharedProps.defaultBorderWidth
                    height: childrenRect.height

                    Rectangle {
                        width: parent.width
                        height: SharedProps.labelHeight
                        border.width: SharedProps.defaultBorderWidth
                        border.color: SharedProps.selectedPalette.accent
                        color: SharedProps.selectedPalette.base

                        DefaultLabel {
                            width: parent.width - SharedProps.margins * 2
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Value")
                        }
                    }

                    DefaultLabel {
                        width: parent.width - SharedProps.margins * 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: SharedProps.colorSamplerToolOptions.colorValues[0] // qmllint disable missing-property
                    }

                    DefaultLabel {
                        width: parent.width - SharedProps.margins * 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: SharedProps.colorSamplerToolOptions.colorValues[1] // qmllint disable missing-property
                    }

                    DefaultLabel {
                        width: parent.width - SharedProps.margins * 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: SharedProps.colorSamplerToolOptions.colorValues[2] // qmllint disable missing-property
                    }

                    DefaultLabel {
                        width: parent.width - SharedProps.margins * 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: SharedProps.colorSamplerToolOptions.colorValues[3] // qmllint disable missing-property
                    }
                }
            }
        }

        Row {
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            SimpleCheckBox {
                id: asPercentageCheck
                checked: SharedProps.colorSamplerToolOptions.asPercentage // qmllint disable missing-property

                function setChecked(_checked) {
                    SharedProps.colorSamplerToolOptions.asPercentage = _checked;
                }
            }

            DefaultLabel {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - asPercentageCheck.width - SharedProps.margins
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Show values as percentages")
            }
        }
    }
}
