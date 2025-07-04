/* Krita - SpecificColorSelector.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Flickable {
    id: specificColorSelector
    anchors.fill: parent
    contentWidth: width
    contentHeight: contentColumn.height
    pixelAligned: true
    clip: true
    flickableDirection: Flickable.VerticalFlick

    property string title: qsTr("Specific Color Selector")

    property bool ratioMode: false
    property bool hsvMode: false

    onHsvModeChanged: {
        if(hsvMode) {
            ratioMode = false;
        }
    }

    function updateColorHSV(_hue, _saturation, _value) {
        SharedProps.foregroundColor = Qt.hsva(_hue, _saturation, _value, 1);
    }

    function updateColorRGB(_r, _g, _b) {
        SharedProps.foregroundColor = Qt.rgba(_r, _g, _b, 1);
    }

    function updateColorHex(_color) {
        SharedProps.foregroundColor = _color;
    }

    function updateControls() {
        hue = foregroundColor.hsvHue;
        saturation = foregroundColor.hsvSaturation;
        value = foregroundColor.hsvValue;
        r = foregroundColor.r;
        g = foregroundColor.g;
        b = foregroundColor.b;
    }

    property color foregroundColor: SharedProps.foregroundColor
    onForegroundColorChanged: {
        updateControls();
    }
    property color backgroundColor: SharedProps.backgroundColor

    property real hue: 0
    property real saturation: 0
    property real value: 0
    property real r: 0
    property real g: 0
    property real b: 0

    Column {
        id: contentColumn
        width: parent.width
        height: childrenRect.height
        spacing: SharedProps.margins

        Row {
            id: modelRow
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins
            z: 100

            TextButton {
                id: specificColorModelButton
                width: parent.width - 2 * (SharedProps.buttonSize + SharedProps.margins)
                text: modelList[selectedModel] + " " + depthList[selectedDepth]

                // TODO: update to load settings from document, and update depthList/profileList content
                // depending on selected model.

                property list<string> modelList: [
                    "CMYK/Alpha",
                    "Grayscale/Alpha",
                    "L*a*b*/Alpha",
                    "RGB/Alpha",
                    "XYZ/Alpha",
                    "YCbCr/Alpha"
                ]
                property int selectedModel: 3

                property list<string> depthList: [
                    "8bit integer/channel",
                    "16bit integer/channel",
                    "16bit float/channel",
                    "32bit float/channel"
                ]
                property int selectedDepth: 0

                property list<string> profileList: [
                    qsTr("sRGB-elle-V2-srgbtrc.icc (Default)"),
                    qsTr("sRGB-elle-V2-g10.icc"),
                    qsTr("scRGB (linear)")
                    // TODO real complete profile list...
                ]
                property int selectedProfile: 0


                onClicked: {
                    checked = !checked;
                }

                Rectangle {
                    id: specificColorMenu
                    width: contentColumn.width
                    height: menuColumn.height + SharedProps.margins * 2
                    anchors.top: parent.bottom
                    anchors.topMargin: SharedProps.smallMargins
                    anchors.left: parent.left
                    color: SharedProps.selectedPalette.base
                    border.width: SharedProps.defaultBorderWidth
                    border.color: SharedProps.selectedPalette.accent
                    visible: specificColorModelButton.checked

                    Column {
                        id: menuColumn
                        width: parent.width - SharedProps.margins * 2
                        height: childrenRect.height
                        anchors.centerIn: parent
                        spacing: SharedProps.margins

                        Row {
                            width: parent.width
                            height: SharedProps.buttonSize
                            spacing: SharedProps.margins

                            DefaultLabel {
                                id: modelLabel
                                width: parent.width * 0.25
                                anchors.verticalCenter: parent.verticalCenter
                                text: qsTr("Model:")
                            }

                            SimpleComboBox {
                                id: modelBox
                                width: parent.width - modelLabel.width - SharedProps.margins
                                menuContent: specificColorModelButton.modelList
                                currentIndex: specificColorModelButton.selectedModel

                                onCurrentIndexChanged: {
                                    specificColorModelButton.selectedModel = currentIndex;
                                }

                                Binding {
                                    target: modelBox
                                    property: "currentIndex"
                                    value: specificColorModelButton.selectedModel
                                }
                            }
                        }

                        Row {
                            width: parent.width
                            height: SharedProps.buttonSize
                            spacing: SharedProps.margins

                            DefaultLabel {
                                width: modelLabel.width
                                anchors.verticalCenter: parent.verticalCenter
                                text: qsTr("Depth:")
                            }

                            SimpleComboBox {
                                id: depthBox
                                width: modelBox.width
                                menuContent: specificColorModelButton.depthList
                                currentIndex: specificColorModelButton.selectedDepth

                                onCurrentIndexChanged: {
                                    specificColorModelButton.selectedDepth = currentIndex;
                                }

                                Binding {
                                    target: depthBox
                                    property: "currentIndex"
                                    value: specificColorModelButton.selectedDepth
                                }
                            }
                        }

                        Row {
                            width: parent.width
                            height: SharedProps.buttonSize
                            spacing: SharedProps.margins

                            DefaultLabel {
                                width: modelLabel.width
                                anchors.verticalCenter: parent.verticalCenter
                                text: qsTr("Profile:")
                            }

                            SimpleComboBox {
                                id: profileBox
                                width: modelBox.width
                                menuContent: specificColorModelButton.profileList
                                currentIndex: specificColorModelButton.selectedProfile

                                onCurrentIndexChanged: {
                                    specificColorModelButton.selectedProfile = currentIndex;
                                }

                                Binding {
                                    target: profileBox
                                    property: "currentIndex"
                                    value: specificColorModelButton.selectedProfile
                                }
                            }
                        }
                    }
                }
            }

            SimpleButton {
                id: resetModelButton
                icon.source: "../images/copies/" + SharedProps.themePrefix + "reload-preset.svg"
                onClicked: {
                    // TODO
                    console.log("Reset specific color selector to image color model")
                    specificColorModelButton.selectedModel = 3;
                    specificColorModelButton.selectedDepth = 0;
                    specificColorModelButton.selectedProfile = 0;
                }
            }

            SimpleButton {
                id: ratioModeButton
                enabled: !specificColorSelector.hsvMode
                checked: specificColorSelector.ratioMode
                icon.source: "../images/copies/" + SharedProps.themePrefix + "ratio.svg"
                onClicked: {
                    // TODO
                    console.log("Switch % mode")
                    specificColorSelector.ratioMode = !specificColorSelector.ratioMode
                }
            }
        }

        Repeater {
            // TODO better way to select model when there'll be more than 2...
            model: specificColorSelector.hsvMode ? hsvModel : rgbModel
        }

        Row {
            id: colorNameRow
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            property int thirdWidth: (width - 2 * SharedProps.margins) / 3

            DefaultLabel {
                width: colorNameRow.thirdWidth
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Color name:")
            }

            SimpleTextField {
                width: colorNameRow.thirdWidth

                property real adaptedValue: (specificColorSelector.value * 100).toFixed(2)

                text: ""
                textLabel: specificColorSelector.foregroundColor // qmllint disable incompatible-type
                dialogTitle: qsTr("Hexadecimal Color")
                placeholder: qsTr("hexadecimal color")
                // RegExp: check for a hexadecimal color
                inputRexExp: "^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})"
                onTextChanged: {
                    specificColorSelector.updateColorHex(text);
                }
                onClicked: {
                    text = specificColorSelector.foregroundColor;
                }
            }

            Rectangle {
                width: colorNameRow.thirdWidth
                height: parent.height
                color: specificColorSelector.foregroundColor
                border.width: SharedProps.defaultBorderWidth
                border.color: SharedProps.selectedPalette.accent
            }
        }

        Row {
            width: parent.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            SimpleRadioButton {
                text: qsTr("RGB")
                checked: !specificColorSelector.hsvMode
            }
            SimpleRadioButton {
                text: qsTr("HSV")
                onCheckedChanged: {
                    specificColorSelector.hsvMode = checked;
                }
            }
        }

        FgBgSwitch {
        }
    }

    ObjectModel {
        id: rgbModel

        Row {
            width: contentColumn.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            DefaultLabel {
                id: channelLabel
                width: parent.width * 0.1
                anchors.verticalCenter: parent.verticalCenter
                //: R from RGB
                text: qsTr("R:")
            }

            ShaderSlider {
                width: parent.width - channelLabel.width - valueField.width - 2 * SharedProps.margins
                float1: specificColorSelector.g // green
                float2: specificColorSelector.b // blue
                fragmentShader: "redSlider.frag.qsb"
                from: 0
                to: 1
                stepSize: 0.0001
                value: specificColorSelector.r
                onMoved: {
                    specificColorSelector.updateColorRGB(value, specificColorSelector.g, specificColorSelector.b);
                }
            }

            SimpleTextField {
                id: valueField
                width: parent.width * 0.2

                property real adaptedValue: specificColorSelector.ratioMode ? Math.round(specificColorSelector.r * 100):
                                                                        Math.round(specificColorSelector.r * 255)
                property string valueToText: specificColorSelector.ratioMode ? adaptedValue + "%" : adaptedValue

                text: ""
                textLabel: valueToText
                dialogTitle: qsTr("Red")
                placeholder: qsTr("red")
                // RegExp: any non-whitespace digit first (^\\d) and any other digit after (+)
                inputRexExp: "^\\d+"
                onTextChanged: {
                    if(specificColorSelector.ratioMode) {
                        var newValue = Math.min(100, Math.max(parseInt(text), 0));
                        specificColorSelector.updateColorRGB(newValue / 100, specificColorSelector.g, specificColorSelector.b);
                    } else {
                        var newValue = Math.min(255, Math.max(parseInt(text), 0));
                        specificColorSelector.updateColorRGB(newValue / 255, specificColorSelector.g, specificColorSelector.b);
                    }
                }
                onClicked: {
                    text = adaptedValue;
                }
            }
        }

        Row {
            width: contentColumn.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            DefaultLabel {
                width: parent.width * 0.1
                anchors.verticalCenter: parent.verticalCenter
                //: G from RGB
                text: qsTr("G:")
            }

            ShaderSlider {
                width: parent.width - channelLabel.width - valueField.width - 2 * SharedProps.margins
                float1: specificColorSelector.r // red
                float2: specificColorSelector.b // blue
                fragmentShader: "greenSlider.frag.qsb"
                from: 0
                to: 1
                stepSize: 0.0001
                value: specificColorSelector.g
                onMoved: {
                    specificColorSelector.updateColorRGB(specificColorSelector.r, value, specificColorSelector.b);
                }
            }

            SimpleTextField {
                width: parent.width * 0.2

                property real adaptedValue: specificColorSelector.ratioMode ? Math.round(specificColorSelector.g * 100):
                                                                        Math.round(specificColorSelector.g * 255)
                property string valueToText: specificColorSelector.ratioMode ? adaptedValue + "%" : adaptedValue

                text: ""
                textLabel: valueToText
                dialogTitle: qsTr("Green")
                placeholder: qsTr("green")
                // RegExp: any non-whitespace digit first (^\\d) and any other digit after (+)
                inputRexExp: "^\\d+"
                onTextChanged: {
                    if(specificColorSelector.ratioMode) {
                        var newValue = Math.min(100, Math.max(parseInt(text), 0));
                        specificColorSelector.updateColorRGB(specificColorSelector.r, newValue / 100, specificColorSelector.b);
                    } else {
                        var newValue = Math.min(255, Math.max(parseInt(text), 0));
                        specificColorSelector.updateColorRGB(specificColorSelector.r, newValue / 255, specificColorSelector.b);
                    }
                }
                onClicked: {
                    text = adaptedValue;
                }
            }
        }

        Row {
            width: contentColumn.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            DefaultLabel {
                width: parent.width * 0.1
                anchors.verticalCenter: parent.verticalCenter
                //: B from RGB
                text: qsTr("B:")
            }

            ShaderSlider {
                width: parent.width - channelLabel.width - valueField.width - 2 * SharedProps.margins
                float1: specificColorSelector.r // red
                float2: specificColorSelector.g // blue
                fragmentShader: "blueSlider.frag.qsb"
                from: 0
                to: 1
                stepSize: 0.0001
                value: specificColorSelector.b
                onMoved: {
                    specificColorSelector.updateColorRGB(specificColorSelector.r, specificColorSelector.g, value);
                }
            }

            SimpleTextField {
                width: parent.width * 0.2

                property real adaptedValue: specificColorSelector.ratioMode ? Math.round(specificColorSelector.g * 100):
                                                                        Math.round(specificColorSelector.g * 255)
                property string valueToText: specificColorSelector.ratioMode ? adaptedValue + "%" : adaptedValue

                text: ""
                textLabel: valueToText
                dialogTitle: qsTr("Blue")
                placeholder: qsTr("blue")
                // RegExp: any non-whitespace digit first (^\\d) and any other digit after (+)
                inputRexExp: "^\\d+"
                onTextChanged: {
                    if(specificColorSelector.ratioMode) {
                        var newValue = Math.min(100, Math.max(parseInt(text), 0));
                        specificColorSelector.updateColorRGB(specificColorSelector.r, specificColorSelector.g, newValue / 100);
                    } else {
                        var newValue = Math.min(255, Math.max(parseInt(text), 0));
                        specificColorSelector.updateColorRGB(specificColorSelector.r, specificColorSelector.g, newValue / 255);
                    }
                }
                onClicked: {
                    text = adaptedValue;
                }
            }
        }
    }

    ObjectModel {
        id: hsvModel

        Row {
            width: contentColumn.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            DefaultLabel {
                width: parent.width * 0.1
                anchors.verticalCenter: parent.verticalCenter
                //: H from HSV
                text: qsTr("H:")
            }

            ShaderSlider {
                width: parent.width - channelLabel.width - valueField.width - 2 * SharedProps.margins
                fragmentShader: "hueSlider.frag.qsb"
                from: 0
                to: 1
                stepSize: 0.0001
                value: specificColorSelector.hue
                onMoved: {
                    specificColorSelector.updateColorHSV(value, specificColorSelector.saturation, specificColorSelector.value);
                }
            }

            SimpleTextField {
                width: parent.width * 0.2

                property real adaptedValue: (specificColorSelector.hue * 360).toFixed(2)

                text: ""
                textLabel: adaptedValue
                dialogTitle: qsTr("Hue")
                placeholder: qsTr("hue")
                // RegExp: any number, possibly including . for decimal separator
                inputRexExp: "([0-9]*[.])?[0-9]*"
                onTextChanged: {
                    var newValue = Math.min(360, Math.max(parseFloat(text), 0));
                    specificColorSelector.updateColorHSV(newValue / 360, specificColorSelector.saturation, specificColorSelector.value);
                }
                onClicked: {
                    text = adaptedValue;
                }
            }
        }

        Row {
            width: contentColumn.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            DefaultLabel {
                width: parent.width * 0.1
                anchors.verticalCenter: parent.verticalCenter
                //: S from HSV
                text: qsTr("S:")
            }

            ShaderSlider {
                width: parent.width - channelLabel.width - valueField.width - 2 * SharedProps.margins
                float1: specificColorSelector.hue
                float2: specificColorSelector.value
                fragmentShader: "saturationSlider.frag.qsb"
                from: 0
                to: 1
                stepSize: 0.0001
                value: specificColorSelector.saturation
                onMoved: {
                    specificColorSelector.updateColorHSV(specificColorSelector.hue, value, specificColorSelector.value);
                }
            }

            SimpleTextField {
                width: parent.width * 0.2

                property real adaptedValue: (specificColorSelector.saturation * 100).toFixed(2)

                text: ""
                textLabel: adaptedValue
                dialogTitle: qsTr("Saturation")
                placeholder: qsTr("saturation")
                // RegExp: any number, possibly including . for decimal separator
                inputRexExp: "([0-9]*[.])?[0-9]*"
                onTextChanged: {
                    var newValue = Math.min(100, Math.max(parseFloat(text), 0));
                    specificColorSelector.updateColorHSV(specificColorSelector.hue, newValue / 100, specificColorSelector.value);
                }
                onClicked: {
                    text = adaptedValue;
                }
            }
        }

        Row {
            width: contentColumn.width
            height: SharedProps.buttonSize
            spacing: SharedProps.margins

            DefaultLabel {
                width: parent.width * 0.1
                anchors.verticalCenter: parent.verticalCenter
                //: V from HSV
                text: qsTr("V:")
            }

            ShaderSlider {
                width: parent.width - channelLabel.width - valueField.width - 2 * SharedProps.margins
                float1: specificColorSelector.hue
                float2: specificColorSelector.saturation
                fragmentShader: "valueSlider.frag.qsb"
                from: 0
                to: 1
                stepSize: 0.0001
                value: specificColorSelector.value
                onMoved: {
                    specificColorSelector.updateColorHSV(specificColorSelector.hue, specificColorSelector.saturation, value);
                }
            }

            SimpleTextField {
                width: parent.width * 0.2

                property real adaptedValue: (specificColorSelector.value * 100).toFixed(2)

                text: ""
                textLabel: adaptedValue
                dialogTitle: qsTr("Value")
                placeholder: qsTr("value")
                // RegExp: any number, possibly including . for decimal separator
                inputRexExp: "([0-9]*[.])?[0-9]*"
                onTextChanged: {
                    var newValue = Math.min(100, Math.max(parseFloat(text), 0));
                    specificColorSelector.updateColorHSV(specificColorSelector.hue, specificColorSelector.saturation, newValue / 100);
                }
                onClicked: {
                    text = adaptedValue;
                }
            }
        }
    }
}
