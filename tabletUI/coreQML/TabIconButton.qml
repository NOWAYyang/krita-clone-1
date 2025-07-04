/* Krita - TabIconButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Rectangle {
    id: tabIconButton
    height: SharedProps.buttonSize
    width: SharedProps.buttonSize
    radius: SharedProps.defaultRadius
    border.width: SharedProps.defaultBorderWidth
    border.color: SharedProps.selectedPalette.accent
    color: buttonInput.pressed ? SharedProps.selectedPalette.accent :
        (tabIconButton.checked ? SharedProps.selectedPalette.highlight :
        SharedProps.selectedPalette.base)

    required property int index
    required property string modelData
    property bool checked: false

    property alias iconSource: buttonIcon.source

    signal clicked

    MouseArea {
        id: buttonInput
        anchors.fill: parent
        onClicked: tabIconButton.clicked()
    }

    Image {
        id: buttonIcon
        source: tabIconButton.modelData
        height: SharedProps.buttonSize - 2 * SharedProps.smallMargins
        width: height
        anchors.centerIn: parent
        // condition needed to avoid setting sourceSize on brush preset icon for better rendering
        sourceSize.width: tabIconButton.modelData.endsWith(".svg") ? width : 200 // 200 is default size of preset thumbnails
    }
}
