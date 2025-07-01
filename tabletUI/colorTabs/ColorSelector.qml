/* Krita - ColorSelector.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Item {
    id: colorSelector
    anchors.fill: parent
    property string title: qsTr("Color Selector")

    function updateColor(_hue, _saturation, _value) {
        SharedProps.foregroundColor = Qt.hsva(_hue, _saturation, _value, 1);
    }

    function updateControls() {
        hue = foregroundColor.hsvHue;
        saturation = foregroundColor.hsvSaturation;
        value = foregroundColor.hsvValue;
    }

    property color foregroundColor: SharedProps.foregroundColor
    onForegroundColorChanged: {
        updateControls();
    }
    property color backgroundColor: SharedProps.backgroundColor

    property double hue: 0
    property double saturation: 0
    property double value: 0

    Item {
        id: selectorArea
        width: parent.width
        anchors.top: parent.top
        anchors.bottom: bottomRow.top
        anchors.bottomMargin: SharedProps.margins

        property bool isHorizontal: width > height

        states: [
            State {
                name: "horizontalFlow"
                when: selectorArea.isHorizontal

                PropertyChanges {
                    selectorRectangle {
                        width: Math.min(selectorArea.width - SharedProps.buttonSize - SharedProps.margins, selectorArea.height)
                        anchors.horizontalCenterOffset: (SharedProps.margins + SharedProps.buttonSize) * -0.5
                    }
                    hueSlider {
                        rotation: 90
                        anchors.leftMargin: (-hueSlider.width + hueSlider.height)* 0.5 +
                                                SharedProps.margins
                        anchors.topMargin: (hueSlider.width - hueSlider.height) * 0.5
                    }
                }
                AnchorChanges {
                    target: hueSlider
                    anchors.left: selectorRectangle.right
                    anchors.top: selectorRectangle.top
                }
            },
            State {
                name: "verticalFlow"
                when: !selectorArea.isHorizontal

                PropertyChanges {
                    selectorRectangle {
                        width: Math.min(selectorArea.height - SharedProps.buttonSize - SharedProps.margins, selectorArea.width)
                        anchors.verticalCenterOffset: (SharedProps.margins + SharedProps.buttonSize) * -0.5
                    }
                    hueSlider {
                        rotation: 0
                        anchors.leftMargin: 0
                        anchors.topMargin: SharedProps.margins
                    }
                }
                AnchorChanges {
                    target: hueSlider
                    anchors.top: selectorRectangle.bottom
                    anchors.left: selectorRectangle.left
                }
            }
        ]

        Item {
            id: selectorRectangle
            height: width
            anchors.centerIn: parent

            ShaderEffect {
                id: rectSelectorShader
                anchors.fill: parent
                property alias hue: colorSelector.hue
                fragmentShader: "colorSelectorRectangle.frag.qsb"
            }

            MouseArea {
                anchors.fill: parent

                property double normalizedX: Math.min(1, Math.max(0, mouseX / width))
                property double normalizedY: 1 - Math.min(1, Math.max(0, mouseY / height))

                onPositionChanged: (mouse)=> {
                    colorSelector.updateColor(colorSelector.hue, normalizedX, normalizedY);
                }
            }

            Item {
                id: selectorHandle
                width: 0
                height: 0
                x: selectorRectangle.width * colorSelector.saturation
                y: selectorRectangle.height * (1 - colorSelector.value)

                Rectangle {
                    id: whiteOutline
                    width: SharedProps.margins * 2 - 2
                    height: width
                    anchors.centerIn: parent
                    radius: width
                    border.color: "white"
                    border.width: 1
                }
                Rectangle {
                    width: whiteOutline.width - 4
                    height: width
                    anchors.centerIn: parent
                    radius: width
                    border.color: "black"
                    border.width: 1
                    color: colorSelector.foregroundColor
                }
            }
        }

        ShaderSlider {
            id: hueSlider
            shaderUrl: "hueSlider.frag.qsb"
            width: selectorRectangle.width
            from: 0
            to: 1
            stepSize: 0.0001
            value: colorSelector.hue
            onMoved: {
                colorSelector.updateColor(value, colorSelector.saturation, colorSelector.value);
            }
        }

    }

    Item {
        id: bottomRow
        anchors.bottom: parent.bottom
        height: SharedProps.buttonSize
        width: parent.width

        Item {
            id: fgBgColors
            width: SharedProps.buttonSize
            height: SharedProps.buttonSize

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                border.width: SharedProps.defaultBorderWidth
                border.color: SharedProps.selectedPalette.accent
                width: parent.width * 0.7
                height: width
                color: colorSelector.backgroundColor
            }
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                border.width: SharedProps.defaultBorderWidth
                border.color: SharedProps.selectedPalette.accent
                width: parent.width * 0.7
                height: width
                color: colorSelector.foregroundColor
            }
        }

        SimpleButton {
            id: fgBgSwitch
            anchors.left: fgBgColors.right
            icon.source: "../images/newIcons/" + SharedProps.themePrefix + "switchValues.svg"

            onClicked: {
                var fgComponents = [SharedProps.foregroundColor.r,
                                    SharedProps.foregroundColor.g,
                                    SharedProps.foregroundColor.b];
                var bgComponents = [SharedProps.backgroundColor.r,
                                    SharedProps.backgroundColor.g,
                                    SharedProps.backgroundColor.b];
                SharedProps.foregroundColor = Qt.rgba(bgComponents[0], bgComponents[1],
                                                      bgComponents[2], 1);
                SharedProps.backgroundColor = Qt.rgba(fgComponents[0], fgComponents[1],
                                                      fgComponents[2], 1);
            }
        }

        DefaultLabel {
            id: imageColorInfo
            anchors {
                left: fgBgSwitch.right
                right: parent.right
                verticalCenter: parent.verticalCenter
            }
            // TODO: fill text with image color info
            text: "RGB/Alpha 8bit int, sRGB-elle-V2-srgbtrc.icc"

        }
    }
}
