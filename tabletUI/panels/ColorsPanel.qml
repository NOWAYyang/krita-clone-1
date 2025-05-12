/* Krita - ColorsPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

PopUpPanel {
    id: colorsPanel
    anchors.top: topBar.bottom
    anchors.bottom: parent.bottom
    title: qsTr("Colors")
    sourceComponent: colorsPanelComponent

    onClosed: {
        canvasScreen.closeOpenedPanel();
    }

    Component {
        id: colorsPanelComponent

        Item {
            anchors.fill: parent
            // TODO
            Column {
                id: tempTextColumn
                anchors.centerIn: parent
                width: parent.width
                height: children.length * SharedProps.labelHeight
                DefaultLabel {
                    width: parent.width
                    text: "Here will be tabs for various color selectors:"
                }
                DefaultLabel {
                    width: parent.width
                    text: "-Advanced color selector"
                }
                DefaultLabel {
                    width: parent.width
                    text: "-Specific color selector"
                }
                DefaultLabel {
                    width: parent.width
                    text: "-Palettes"
                }
                DefaultLabel {
                    width: parent.width
                    text: "-Color history"
                }
                DefaultLabel {
                    width: parent.width
                    text: "..."
                }
            }
        }
    }
}
