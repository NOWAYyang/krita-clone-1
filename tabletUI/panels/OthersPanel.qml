/* Krita - OthersPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

PopUpPanel {
    id: othersPanel
    anchors.top: topBar.bottom
    anchors.bottom: parent.bottom
    title: qsTr("Others")
    sourceComponent: othersPanelComponent

    onClosed: {
        canvasScreen.closeOpenedPanel();
    }

    Component {
        id: othersPanelComponent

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
                    text: "Here will be tabs for various other panels:"
                }
                DefaultLabel {
                    width: parent.width
                    text: "-Document info (what is on bottom bar of desktop version)"
                }
                DefaultLabel {
                    width: parent.width
                    text: "-Global settings"
                }
                DefaultLabel {
                    width: parent.width
                    text: "-Potentially any other useful docker..."
                }
            }
        }
    }
}

