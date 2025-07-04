/* Krita - ColorHistory.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Item {
    anchors.fill: parent
    property string title: qsTr("Color History")

    DefaultLabel {
        anchors.centerIn: parent
        text: "Here will be Color History."
    }
}
