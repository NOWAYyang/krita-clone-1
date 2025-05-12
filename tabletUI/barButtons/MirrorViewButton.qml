/* Krita - MirrorViewButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

SimpleButton {
    icon.source: "../images/copies/" + SharedProps.themePrefix + "mirror-view.svg"

    onClicked: {
        checked = !checked;
        console.log("Mirror view switched"); // TODO
    }
}
