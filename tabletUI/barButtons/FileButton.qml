/* Krita - FileButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import "../coreQML"

SimpleButton {
    icon.source: "../images/copies/" + SharedProps.themePrefix + "document-new.svg"

    onClicked: {
        // qmllint disable unqualified
        var buttonPosition = this.mapToItem(canvasScreen, 0, 0);
        fileMenuPanel.x = Math.max(0,
            Math.min(canvasScreen.width - fileMenuPanel.width,
            buttonPosition.x - (fileMenuPanel.width - this.width) * 0.5));
        canvasScreen.openPanel(fileMenuPanel);
        // qmllint enable unqualified
    }
}
