/* Krita - ControlBlendingMode.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: controlBlendingMode
    SimpleDropDownMenu { // TODO: replace with a more advanced dedicated dropdown, with global shared model
        id: layerBlendingModes
        width: parent.width
        menuContent: ["Normal", "Addition", "Multiply", "Overlay", "Screen"]
        enabled: true
        menuIndex: 0
        // onMenuIndexChanged: {
        //     console.log("Brush blending mode set to " + menuContent[menuIndex]) // TODO
        // }
    }
}
