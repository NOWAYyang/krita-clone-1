/* Krita - ToolControls.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../coreQML"

Rectangle {
    id: toolControls
    height: SharedProps.buttonSize + SharedProps.margins + SharedProps.defaultRadius
    color: SharedProps.selectedPalette.base
    border.width: SharedProps.defaultBorderWidth
    border.color: SharedProps.selectedPalette.accent
    anchors.leftMargin: -SharedProps.defaultRadius
    anchors.rightMargin: -SharedProps.defaultRadius
    radius: SharedProps.defaultRadius

    Row {
        id: toolControlsRow
        anchors.fill: parent
        anchors.topMargin: anchors.bottomMargin + SharedProps.defaultRadius
        anchors.bottomMargin: SharedProps.smallMargins
        anchors.leftMargin: SharedProps.panelLeftSide ? anchors.topMargin: anchors.bottomMargin
        anchors.rightMargin: SharedProps.panelLeftSide ? anchors.bottomMargin : anchors.topMargin
        layoutDirection: SharedProps.panelLeftSide ? Qt.LeftToRight : Qt.RightToLeft
        spacing: SharedProps.defaultRadius

        SimpleCheckBox {
            id: toolControlsButton
            checked: true
        }

        Loader {
            id: toolControlsLoader
            height: parent.height
            width: parent.width - toolControlsButton.width - parent.spacing
            source: "PaintToolControls.qml" // TODO set source depending on selected tool category
        }
    }

    states: [
        State {
            name: "folded"
            when: !toolControlsButton.checked
            PropertyChanges {
                toolControls {
                    width: toolControls.height
                }
                toolControlsLoader {
                    visible: false
                }
            }
        },
        State {
            name: "unfolded"
            when: toolControlsButton.checked
                PropertyChanges {
                toolControls {
                    width: toolControls.parent.width + 2 * SharedProps.defaultRadius
                }
                toolControlsLoader {
                    visible: true
                }
            }
        }
    ]
}
