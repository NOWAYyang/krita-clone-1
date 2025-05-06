/* Krita - DialogCreate.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Rectangle {
    id: dialogCreate
    color: SharedProps.selectedPalette.base
    width: Math.min(20 * SharedProps.buttonSize, parent.width)
    height: Math.min(20 * SharedProps.buttonSize, parent.height)
    anchors.centerIn: parent

    MouseArea {
        anchors.fill: parent
    }

    SimpleButton {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: SharedProps.mediumMargins
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "back.svg"

        onClicked: {
            dialogCreate.visible = false
        }
    }
}
