/* Krita - ControlOpacity.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: controlOpacity
    TextSlider {
        id: controlSlider
        anchors.left: parent.left
        anchors.top: parent.top
        width: parent.width - SharedProps.buttonSize
        text: qsTr("Opacity: %1").arg(value)
        from: 0
        to: 100
        enabled: true
        value: SharedProps.brushPresetOpacity

        onValueChanged: {
            SharedProps.brushPresetOpacity = value;
        }
    }

    SimpleButton {
        anchors.left: controlSlider.right
        anchors.top: parent.top
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "opacityGrid.svg"
        onClicked: {
            console.log("Display opacity grid selector")
        }
    }
}
