/* Krita - ToolButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: toolButton
    height: SharedProps.buttonSize
    width: SharedProps.buttonSize

    property bool selected: SharedProps.selectedToolIconPath === icon.source

    property string toolName: ""
    property ToolCategoryObject toolCategory: null

    icon.source: "../images/tools/" + SharedProps.themePrefix + toolName + ".svg"

    onClicked: {
        SharedProps.selectedTool = toolName;
        toolCategory.selectedTool = toolName;
    }

    background: Rectangle {
        width: toolButton.width
        height: toolButton.height
        radius: SharedProps.defaultRadius
        opacity: enabled ? 1 : 0.3
        color: toolButton.selected ? SharedProps.selectedPalette.highlight :
        (toolButton.down ? SharedProps.selectedPalette.accent :
        SharedProps.selectedPalette.base)
    }
    contentItem: Image {
        source: toolButton.icon.source
        anchors.fill: toolButton
        anchors.margins: SharedProps.smallMargins
        sourceSize.width: width
        sourceSize.height: height
    }
}
