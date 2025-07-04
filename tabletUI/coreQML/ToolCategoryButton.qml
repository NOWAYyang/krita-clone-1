/* Krita - ToolCategoryButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

ToolButton {
    id: toolCategoryButton
    toolName: toolCategory.selectedTool

    // qmllint disable unqualified
    onPressed: {
        toolCategoryPanel.pressedButton = this;
        toolCategoryPanel.panelTimer.restart();
        if(toolCategoryPanel.visible) {
            canvasScreen.closeOpenedPanel();
        }
    }
    onCanceled: {
        toolCategoryPanel.panelTimer.stop();
    }
    onReleased: {
        toolCategoryPanel.panelTimer.stop();
    }
     // qmllint enable unqualified

    Rectangle {
        z: 1
        id: dropdownBg
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: SharedProps.margins + 2
        height: width
        radius: width
        color: toolCategoryButton.background.color //qmllint disable missing-property

        Image {
            source: "../images/newIcons/" + SharedProps.themePrefix + "dropdownArrow.svg"
            anchors.fill: parent
            anchors.margins: 1
            sourceSize.width: width
            sourceSize.height: height
        }
    }
}
