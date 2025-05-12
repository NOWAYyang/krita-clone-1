/* Krita - LineSpacer.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    width: parent.width
    height: SharedProps.smallMargins * 2 + SharedProps.defaultBorderWidth

    Rectangle {
        width: parent.width
        height: SharedProps.defaultBorderWidth
        color: SharedProps.selectedPalette.accent
        y: SharedProps.smallMargins
    }
}

