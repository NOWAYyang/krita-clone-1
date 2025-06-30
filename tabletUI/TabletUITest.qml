/* Krita - TabletUITest.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

// Same file as TabletUI.qml, but without the "import kritaTabletModule"
// to be able to test with qml runtime tool without compiling.
import QtQuick
import "coreQML"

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
        // active: false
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
