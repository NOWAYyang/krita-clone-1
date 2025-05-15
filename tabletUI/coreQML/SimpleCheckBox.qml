/* Krita - SimpleCheckBox.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic

MouseArea {
    id: simpleCheckBox
    height: SharedProps.buttonSize
    width: SharedProps.buttonSize

    property bool checked: false

    // default switch
    onClicked: {
        checked = !checked;
    }

    Rectangle {
        id: outlineRect
        anchors.fill: parent
        anchors.margins: SharedProps.margins
        radius: width
        opacity: simpleCheckBox.enabled ? 1 : 0.3
        color: simpleCheckBox.down || simpleCheckBox.checked ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.base
        border.width: SharedProps.defaultBorderWidth
        border.color: SharedProps.selectedPalette.text
    }

    Rectangle {
        id: checkedRect
        visible: simpleCheckBox.checked
        opacity: outlineRect.opacity
        anchors.fill: parent
        anchors.margins: SharedProps.margins + SharedProps.defaultBorderWidth * 2
        radius: width
        color: SharedProps.selectedPalette.text
    }
}
