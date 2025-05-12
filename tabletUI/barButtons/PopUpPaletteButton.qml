/* Krita - PopUpPaletteButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

SimpleButton {
    icon.source: "../images/newIcons/" + SharedProps.themePrefix + "popUpPalette.svg"

    onClicked: {
        checked = !checked;
        console.log("Pop-up palette switched"); // TODO
    }
}
