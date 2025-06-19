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
                    spacing: SharedProps.smallMargins

                    onCurrentIndexChanged: {
                        console.log("Selection mode changed to " + tabIconList[currentIndex]); // TODO...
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
                value: 1

                onPressedChanged: {
                    if(!pressed)
                        console.log("Set color picker radius value: " + value); // TODO...
                }
            }

            TextSlider {
                id: controlSlider
                width: 5 * SharedProps.buttonSize
                text: qsTr("Blend: %1%").arg(value)
                from: 0
                to: 100
                enabled: true
                value: 100

                onPressedChanged: {
                    if(!pressed)
                        console.log("Set color picker Blend value: " + value + "%"); // TODO...
                }
            }
        }
    }
}
