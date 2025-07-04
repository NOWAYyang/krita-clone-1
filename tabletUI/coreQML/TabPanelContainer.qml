/* Krita - TabPanelContainer.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: tabPanelContainer

    property int currentIndex: -1

    onCurrentIndexChanged: {
        var currentItem
        for(var i = 0; i < tabPanelContainer.children.length; i++) {
            tabPanelContainer.children[i].visible = false;
            if(i === currentIndex) {
                currentItem = tabPanelContainer.children[i];
            }
        }
        if(currentItem) {
            currentItem.visible = true;
        }
    }
}
