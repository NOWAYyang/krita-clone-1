/* Krita - ShaderSlider.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic
import "../coreQML"

Slider {
    id: control
    focusPolicy: Qt.NoFocus
    stepSize: 0.001
    height: SharedProps.buttonSize
    opacity: enabled ? 1 : 0.3

    property alias fragmentShader: shaderBackground.fragmentShader
    property alias float1: shaderBackground.float1
    property alias float2: shaderBackground.float2
    property alias float3: shaderBackground.float3

    handle: Rectangle {
        x: control.visualPosition * (control.width - width)
        y: control.topPadding + control.availableHeight * 0.5 - height * 0.5
        width: 0
        height: parent.height
        Image {
            x: -width * 0.5
            y: parent.height
            width: SharedProps.margins
            height: width
            sourceSize.width: width
            source: "../images/newIcons/" + SharedProps.themePrefix + "sliderArrow.svg"
        }
    }

    background: Item {
        width: control.width
        height: control.height

        ShaderEffect {
            id: shaderBackground
            property real float1: 0
            property real float2: 0
            property real float3: 0
            anchors.fill: parent
        }
    }
}

