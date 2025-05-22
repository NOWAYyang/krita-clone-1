/* Krita - DialogCreate.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

PopUpPanel {
    id: popUpPanel
    title: qsTr("Create new document")
    height: parent.height
    centeredPanel: true
    sourceComponent: createDocComponent

    onClosed: {
        popUpPanel.visible = false;
    }

    Component {
        id: createDocComponent
        Item {
        }
    }
}
