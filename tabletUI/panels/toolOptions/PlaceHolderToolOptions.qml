/* Krita - PlaceHolderToolOptions.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../../coreQML"

Item {
    id: placeHolderToolOptions
    width: parent.width
    height: toolSettings.height // qmllint disable unqualified

    DefaultLabel {
        width: parent.width
        anchors.centerIn: parent
        text: "Here will be tool options for " + SharedProps.selectedTool
    }
}
