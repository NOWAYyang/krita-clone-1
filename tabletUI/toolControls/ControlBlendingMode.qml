/* Krita - ControlBlendingMode.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Item {
    id: controlBlendingMode
    BlendingModeBox { // TODO: update after refactoring BlendingModeBox with proper model...
        id: paintBlendingMode
        width: parent.width
        selectedBlendingMode: SharedProps.brushPresetBlendingMode

        onSelectedBlendingModeChanged: {
            SharedProps.brushPresetBlendingMode = selectedBlendingMode;
        }
    }
}
