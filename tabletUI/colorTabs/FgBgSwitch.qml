/* Krita - FgBgSwitch.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Item {
    id: fgBgSwitch
    width: childrenRect.width
    height: childrenRect.height

    Item {
        id: fgBgColors
        width: SharedProps.buttonSize
        height: SharedProps.buttonSize

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            border.width: SharedProps.defaultBorderWidth
            border.color: SharedProps.selectedPalette.accent
            width: parent.width * 0.7
            height: width
            color: SharedProps.backgroundColor
        }
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            border.width: SharedProps.defaultBorderWidth
            border.color: SharedProps.selectedPalette.accent
            width: parent.width * 0.7
            height: width
            color: SharedProps.foregroundColor
        }
    }

    SimpleButton {
        id: switchButton
        anchors.left: fgBgColors.right
        icon.source: "../images/newIcons/" + SharedProps.themePrefix + "switchValues.svg"

        onClicked: {
            var fgComponents = [SharedProps.foregroundColor.r,
            SharedProps.foregroundColor.g,
            SharedProps.foregroundColor.b];
            var bgComponents = [SharedProps.backgroundColor.r,
            SharedProps.backgroundColor.g,
            SharedProps.backgroundColor.b];
            SharedProps.foregroundColor = Qt.rgba(bgComponents[0], bgComponents[1],
                                                  bgComponents[2], 1);
            SharedProps.backgroundColor = Qt.rgba(fgComponents[0], fgComponents[1],
                                                  fgComponents[2], 1);
        }
    }
}
