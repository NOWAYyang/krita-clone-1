/* Krita - LayerItemButton.qml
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

    checkable: true

    background: Item {}
    contentItem: Image {
        source: simpleButton.icon.source
        anchors.fill: simpleButton
        anchors.margins: SharedProps.smallMargins
        sourceSize.height: height
        fillMode: Image.PreserveAspectFit
    }
}
