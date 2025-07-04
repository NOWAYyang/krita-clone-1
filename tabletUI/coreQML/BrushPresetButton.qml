/* Krita - BrushPresetButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: brushPresetButton
    // width set in parent repeater
    height: width
    checked: uid === SharedProps.selectedBrushPresetUid

    required property string uid
    required property string name
    required property string iconSource
    required property bool dirty
    property bool broken: false

    onClicked: {
        SharedProps.selectedBrushPresetUid = uid;
        SharedProps.selectedBrushPresetName = name;
        SharedProps.selectedBrushPresetDirty = dirty;
    }

    background: Rectangle {
        width: brushPresetButton.width
        height: brushPresetButton.height
        radius: 0
        color: brushPresetButton.down || brushPresetButton.checked ? SharedProps.selectedPalette.highlight : "transparent"
    }
    contentItem: Image {
        source: brushPresetButton.iconSource
        anchors.fill: brushPresetButton
        anchors.margins: SharedProps.smallMargins
    }

    // Modified-Preset icon
    Image {
        z: 10
        sourceSize.width: Math.floor(brushPresetButton.contentItem.width * 0.3)
        anchors.top: brushPresetButton.contentItem.top
        anchors.left: brushPresetButton.contentItem.left
        anchors.margins: Math.floor(brushPresetButton.contentItem.width * 0.1)
        source: "../images/copies/dirty-preset.svg"
        visible: brushPresetButton.dirty
    }

    // Broken preset icon
    // Image {
    //     width:
    //     height:
    //     source:
    // }

    Rectangle {
        z: 10
        anchors.fill: parent
        color: SharedProps.selectedPalette.highlight
        opacity: 0.3
        visible: brushPresetButton.checked
    }
}
