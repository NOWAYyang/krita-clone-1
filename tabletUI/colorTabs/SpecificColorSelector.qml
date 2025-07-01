/* Krita - SpecificColorSelector.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Item {
    anchors.fill: parent
    property string title: qsTr("Specific Color Selector")

    DefaultLabel {
        anchors.centerIn: parent
        text: "Here will be Specific Color Selector."
    }
}
