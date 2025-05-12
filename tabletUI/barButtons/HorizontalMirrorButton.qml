/* Krita - HorizontalMirrorButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

SimpleButton {
    icon.source: "../images/copies/" + SharedProps.themePrefix + "symmetry-horizontal.svg"

    onClicked: {
        checked = !checked;
        console.log("Horizontal mirror switched"); // TODO
    }
}
