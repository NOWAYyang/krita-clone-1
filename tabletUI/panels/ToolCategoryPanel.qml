/* Krita - ToolCategoryPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Rectangle {
    id: toolCategoryPanel
    visible: false
    color: SharedProps.selectedPalette.base
    anchors.top: topBar.bottom
    width: toolsFlow.width + 2 * SharedProps.margins
    height: toolsFlow.height + 2 * SharedProps.margins

    property QtObject toolCategory: SharedProps.paintingTools // default init
    readonly property list<string> toolList: toolCategory.toolList

    property Item pressedButton
    property alias panelTimer: panelTimer

    Flow {
        id: toolsFlow
        anchors.centerIn: parent
        // Size defined for maximum 8 tools in a category/toolList
        width: Math.min(4, toolCategoryPanel.toolList.length) * (SharedProps.buttonSize + SharedProps.smallMargins)
            - SharedProps.smallMargins
        height: Math.max(1, Math.ceil(toolCategoryPanel.toolList.length * 0.25)) *
            (SharedProps.buttonSize + SharedProps.smallMargins) - SharedProps.smallMargins
        spacing: SharedProps.smallMargins
        Repeater {
            model: toolCategoryPanel.toolList
            delegate: ToolButton {
                toolName: modelData
                toolCategory: toolCategoryPanel.toolCategory
                onClicked: {
                    SharedProps.selectedTool = toolName;
                    toolCategory.selectedTool = toolName;
                    canvasScreen.closeOpenedPanel();
                }
            }
        }
    }

    Timer {
        id: panelTimer
        interval: 500
        onTriggered: {
            console.log("Show tool category pop-up");
            canvasScreen.closeOpenedPanel();
            toolCategoryPanel.toolCategory = pressedButton.toolCategory;
            var buttonPosition = pressedButton.mapToItem(canvasScreen, 0, 0);
            toolCategoryPanel.x = Math.max(0,
                Math.min(canvasScreen.width - toolCategoryPanel.width,
                buttonPosition.x - (toolCategoryPanel.width - pressedButton.width) * 0.5));
            canvasScreen.openPanel(toolCategoryPanel);
        }
    }
}
