/* Krita - PaletteSelectionButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic
import "../colorTabs/paletteComponents"

AbstractButton {
    id: paletteSelectionButton
    width: parent ? parent.width : 0
    height: SharedProps.buttonSize
    checked: palette === SharedProps.selectedColorPalette

    required property string uid
    required property PaletteObject palette

    onClicked: {
        SharedProps.selectedColorPalette = palette;
    }

    background: Rectangle {
        width: paletteSelectionButton.width
        height: paletteSelectionButton.height
        radius: 0
        color: paletteSelectionButton.down || paletteSelectionButton.checked ? SharedProps.selectedPalette.highlight : "transparent"
    }
    contentItem: Item {
        anchors.fill: paletteSelectionButton
        anchors.margins: SharedProps.smallMargins

        Image {
            id: palettePreview
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: SharedProps.smallMargins
        }

        DefaultLabel {
            anchors.left: palettePreview.right
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: paletteSelectionButton.palette.title
        }
    }
}

