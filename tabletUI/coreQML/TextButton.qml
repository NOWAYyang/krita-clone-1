/* Krita - TextButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: textButton
    height: SharedProps.buttonSize

    font.pixelSize: contentItem.height * 0.5

    background: Rectangle {
        width: textButton.width
        height: textButton.height
        radius: SharedProps.defaultRadius
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth
        opacity: enabled ? 1 : 0.3
        color: textButton.down || textButton.checked ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.base
    }
    contentItem: Text {
        text: textButton.text
        color: textButton.down || textButton.checked ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
        anchors.fill: textButton
        anchors.margins: SharedProps.smallMargins
        font: textButton.font
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        fontSizeMode: Text.Fit
        elide: Text.ElideRight
    }
}
