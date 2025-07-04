/* Krita - LongPressMenuButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

SimpleButton {
    id: longPressMenuButton

    property Item menu: null
    required property Component menuComponent

    property bool triggerSimpleClicked: true

    checked: menu && menu.visible

    onPressed: {
        triggerSimpleClicked = true;
        buttonTimer.restart();
    }
    onCanceled: {
        buttonTimer.stop();
    }
    onReleased: {
        buttonTimer.stop();
    }

    signal longPressed()
    // use simpleClicked instead of clicked to not trigger click after longPressed
    signal simpleClicked()

    onLongPressed: {
        triggerSimpleClicked = false;
        toggleMenu();
    }

    onClicked: {
        if(triggerSimpleClicked) {
            if(checked) {
                menu.hideMenu(); // qmllint disable missing-property
            } else {
                simpleClicked();
            }
        }
    }

    function toggleMenu() {
        if(menu === null) {
            menu = menuComponent.createObject(longPressMenuButton);
            menu.showMenu();
        } else if(!menu.visible) {
            menu.showMenu();
        } else {
            menu.hideMenu();
        }
    }

    Timer {
        id: buttonTimer
        interval: 500
        onTriggered: {
            longPressMenuButton.longPressed();
        }
    }

    Rectangle {
        z: 1
        id: dropdownBg
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: SharedProps.margins + 2
        height: width
        radius: width
        color: longPressMenuButton.background.color // qmllint disable missing-property

        Image {
            source: "../images/newIcons/" + SharedProps.themePrefix + "dropdownArrow.svg"
            anchors.fill: parent
            anchors.margins: 1
            sourceSize.width: width
            sourceSize.height: height
        }
    }
}
