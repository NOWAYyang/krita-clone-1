/* Krita - SimpleMenuButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

SimpleButton {
    id: simpleMenuButton

    property Item menu: null
    required property Component menuComponent

    checked: menu && menu.visible

    onClicked: {
        toggleMenu();
    }

    function toggleMenu() {
        if(menu === null) {
            menu = menuComponent.createObject(simpleMenuButton);
            menu.showMenu();
        } else if(!menu.visible) {
            menu.showMenu();
        } else {
            menu.hideMenu();
        }
    }
}
