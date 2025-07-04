/* Krita - PanToolOptions.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../../coreQML"

Item {
    id: panToolOptions
    width: parent.width
    height: childrenRect.height

    DefaultLabel {
        width: parent.width
        text: qsTr("No options.")
    }
}
