/* Krita - ColorSamplerControls.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Item {
    id: controlsArea
    HorizontalScrollBar {
        model: ObjectModel {

            Item {
                id: samplerModeContainer
                width: modeBar.width
                height: modeBar.height

                TabIconBar {
                    id: modeBar
                    anchors.centerIn: parent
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
            }

            TextSlider {
                id: radiusSlider
                width: 5 * SharedProps.buttonSize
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
                width: 5 * SharedProps.buttonSize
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
        }
    }
}
