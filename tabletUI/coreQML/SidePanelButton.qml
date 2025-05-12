/* Krita - SidePanelButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: sidePanelButton
    height: SharedProps.buttonSize + SharedProps.margins
    width: height + SharedProps.defaultRadius

    property Item linkedPanel: null

    // needed to avoid setting sourceSize on brush preset icon for better rendering
    property bool isSVG: true

    onClicked: {
        if(linkedPanel) {
            linkedPanel.visible = true;
        }
    }

    background: Rectangle {
        width: sidePanelButton.width
        height: sidePanelButton.height
        radius: SharedProps.defaultRadius
        border.width: SharedProps.defaultBorderWidth
        border.color: SharedProps.selectedPalette.accent
        color: sidePanelButton.selected ? SharedProps.selectedPalette.highlight :
            (sidePanelButton.down ? SharedProps.selectedPalette.accent :
            SharedProps.selectedPalette.base)
    }
    contentItem: Image {
        source: sidePanelButton.icon.source
        anchors.fill: sidePanelButton
        anchors.margins: SharedProps.margins
        anchors.leftMargin: SharedProps.panelLeftSide ? SharedProps.defaultRadius +  SharedProps.margins :  SharedProps.margins
        anchors.rightMargin: SharedProps.panelLeftSide ?  SharedProps.margins : SharedProps.defaultRadius +  SharedProps.margins
        sourceSize.width: sidePanelButton.isSVG ? width : 200 // 200 is default size of preset thumbnails
    }
}
