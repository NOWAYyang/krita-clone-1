/* Krita - ControlSize.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: controlSize
    TextSlider {
        id: controlSlider
        anchors.left: parent.left
        anchors.top: parent.top
        width: parent.width - SharedProps.buttonSize
        text: qsTr("Size: %1").arg(SharedProps.brushPresetSize)
        from: 0.1
        to: 10 //~Math.pow(1000, 1/3), for a max size of 1000px
        stepSize: 0.1
        enabled: true
        value: dividedValue

        property real dividedValue: Math.pow(SharedProps.brushPresetSize, 1/3)
        property real multipliedValue: 1

        onVisualPositionChanged: {
            multipliedValue = Math.pow(value, 3).toFixed(2);
            SharedProps.brushPresetSize = Math.min(1000, Math.max(0.1, multipliedValue));
        }
    }

    SimpleButton {
        anchors.left: controlSlider.right
        anchors.top: parent.top
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "sizeGrid.svg"
        onClicked: {
            console.log("Display size grid selector")
        }
    }
}
