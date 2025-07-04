/* Krita - TextIconButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: button
    height: SharedProps.buttonSize
    background: Rectangle {
        width: button.width
        height: button.height
        radius: SharedProps.defaultRadius
        border.color: SharedProps.selectedPalette.accent
        border.width: SharedProps.defaultBorderWidth
        opacity: enabled ? 1 : 0.3
        color: button.down ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.base
    }
    contentItem: Item {
        anchors.fill: button
        anchors.margins: SharedProps.smallMargins
        Image {
            id: iconImage
            source: button.icon.source
            height: parent.height
            width: source != "" ? height : 0
            sourceSize.height: height
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: button.text != "" ? (label.paintedWidth + SharedProps.smallMargins) * -0.5 : 0
        }
        Text {
            id: label
            text: button.text
            color: button.down ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
            width: parent.width - iconImage.width - SharedProps.smallMargins
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: iconImage.source != "" ? (iconImage.width + SharedProps.smallMargins) * 0.5 : 0
            height: parent.height
            font.pixelSize: height * 0.5
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            fontSizeMode: Text.Fit
            elide: Text.ElideRight
        }
    }
}
