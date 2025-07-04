/* Krita - TabletUI.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "coreQML"
import kritaTabletModule

Window {
    id: rootWindow
    visible: true
    width: 1280
    height: 800
    minimumWidth: 320
    minimumHeight: 320
    color: SharedProps.selectedPalette.window

    HomeScreen {
        id: homeScreen
    }

    Loader {
        id: canvasScreenLoader
        anchors.fill: parent
        source: "CanvasScreen.qml"
        active: false
    }

    Loader {
        id: dialogLoader
        anchors.fill: parent
    }

    MobileTextField {
        id: mobileTextField
    }

    MobileTextArea {
        id: mobileTextArea
    }
}
