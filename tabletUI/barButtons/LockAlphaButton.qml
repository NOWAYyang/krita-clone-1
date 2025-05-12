/* Krita - LockAlphaButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

SimpleButton {
    icon.source: checked ? "../images/copies/" + SharedProps.themePrefix + "bar-transparency-locked.svg" :
                        "../images/copies/" + SharedProps.themePrefix + "bar-transparency-unlocked.svg"

    onClicked: {
        checked = !checked;
        console.log("Gloabl alpha lock switched"); // TODO
    }
}
