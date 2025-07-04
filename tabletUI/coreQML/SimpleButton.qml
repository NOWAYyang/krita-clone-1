/* Krita - SimpleButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: simpleButton
    height: SharedProps.buttonSize
    width: SharedProps.buttonSize

    background: Rectangle {
        width: simpleButton.width
        height: simpleButton.height
        radius: SharedProps.defaultRadius
        opacity: enabled ? 1 : 0.5
        color: simpleButton.down || simpleButton.checked ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.base
    }
    contentItem: Image {
        source: simpleButton.icon.source
        opacity: enabled ? 1 : 0.5
        anchors.fill: simpleButton
        anchors.margins: SharedProps.smallMargins
        sourceSize.width: width
        sourceSize.height: height
    }
}
