/* Krita - OptionalPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

// A placeholder panel to show how OthersPanel works.

import QtQuick
import "../../coreQML"

Item {
    anchors.fill: parent

    DefaultLabel {
        anchors.centerIn: parent
        text: "This is " + othersPanel.title // qmllint disable unqualified
    }
}
