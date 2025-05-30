/* Krita - LongPressButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

SimpleButton {
    id: longPressButton

    onPressed: {
        buttonTimer.restart();
    }
    onCanceled: {
        buttonTimer.stop();
    }
    onReleased: {
        buttonTimer.stop();
    }

    signal longPressed()

    Timer {
        id: buttonTimer
        interval: 500
        onTriggered: {
            longPressButton.canceled();
            longPressButton.longPressed();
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
        color: longPressButton.background.color // qmllint disable missing-property

        Image {
            source: "../images/newIcons/" + SharedProps.themePrefix + "dropdownArrow.svg"
            anchors.fill: parent
            anchors.margins: 1
            sourceSize.width: width
            sourceSize.height: height
        }
    }
}
