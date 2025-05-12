/* Krita - CheckableButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

SimpleButton {
    id: checkableButton

    background: Rectangle {
        width: simpleButton.width
        height: simpleButton.height
        radius: SharedProps.defaultRadius
        opacity: enabled ? 1 : 0.3
        color: simpleButton.down || simpleButton.checked ? SharedProps.selectedPalette.accent : SharedProps.selectedPalette.base
    }
}
