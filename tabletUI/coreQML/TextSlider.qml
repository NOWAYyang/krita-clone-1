/* Krita - TextSlider.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic

Slider {
    id: control
    focusPolicy: Qt.NoFocus
    stepSize: 1
    height: SharedProps.buttonSize

    property string text: control.value
    property int margins: availableHeight * 0.1

    handle: Item {
        x: control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + control.availableHeight * 0.5 - height * 0.5
        width: 0
    }

    background: Rectangle {
        x: control.leftPadding
        anchors.verticalCenter: parent.verticalCenter
        width: control.availableWidth
        height: control.height
        color: SharedProps.selectedPalette.base

        Text {
            id: bottomText
            text: control.text
            width: control.availableWidth - control.margins * 4
            height: control.height - control.margins * 2
            x: control.margins * 2
            y: control.margins
            color: SharedProps.selectedPalette.text
            font.pixelSize: height * 0.5
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            fontSizeMode: Text.Fit
            elide: Text.ElideRight
        }

        Rectangle {
            width: handle.x
            height: parent.height
            color: SharedProps.selectedPalette.highlight
            clip: true

            Text {
                text: control.text
                width: bottomText.width
                height: bottomText.height
                x: control.margins * 2
                y: control.margins
                color: SharedProps.selectedPalette.highlightedText
                font.pixelSize: height * 0.5
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                fontSizeMode: Text.Fit
                elide: Text.ElideRight
            }
        }
    }

    Rectangle {
        anchors.fill: background
        border.width: SharedProps.defaultBorderWidth
        border.color: SharedProps.selectedPalette.accent
        color: "#00000000"
    }
}
