/* Krita - LayersPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

PopUpPanel {
    id: layersPanel
    anchors.top: topBar.bottom
    anchors.bottom: parent.bottom
    title: qsTr("Layers")
    sourceComponent: layersPanelComponent

    onClosed: {
        canvasScreen.closeOpenedPanel();
    }

    Component {
        id: layersPanelComponent

        Item {
            anchors.fill: parent
            // TODO
            DefaultLabel {
                width: parent.width
                anchors.centerIn: parent
                text: "Here will be layers."
            }
        }
    }
}
