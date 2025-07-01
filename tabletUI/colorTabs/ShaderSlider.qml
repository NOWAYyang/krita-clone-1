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

    property url shaderUrl: ""

    handle: Rectangle {
        x: control.visualPosition * (control.width - width)
        y: control.topPadding + control.availableHeight * 0.5 - height * 0.5
        width: 0
        height: parent.height
        Rectangle {
            x: 0
            height: parent.height
            width: 1
            color: "black"
        }
        Rectangle {
            x: -1
            height: parent.height
            width: 1
            color: "white"
        }
    }

    background: Item {
        anchors.verticalCenter: parent.verticalCenter
        width: control.width
        height: control.height

        ShaderEffect {
            id: rectSelectorShader
            anchors.fill: parent
            fragmentShader: control.shaderUrl
        }
    }
}

