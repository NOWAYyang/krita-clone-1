/* Krita - SimpleTextField.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Rectangle {
    id: simpleTextField
    width: parent.width
    height: SharedProps.buttonSize
    color: fieldClick.pressed ? SharedProps.selectedPalette.accent :
        SharedProps.selectedPalette.alternateBase
    border.width: SharedProps.defaultBorderWidth
    border.color: SharedProps.selectedPalette.accent

    property string text: ""
    property alias textLabel: textLabel.text // Customize displayed text with textLabel
    property string dialogTitle: ""
    property string placeholder: ""
    property string inputRexExp: ""

    signal clicked()

    DefaultLabel {
        id: textLabel
        anchors {
            left: parent.left
            right: parent.right
            margins: SharedProps.smallMargins
            verticalCenter: parent.verticalCenter
        }
        color: fieldClick.pressed ? SharedProps.selectedPalette.highlightedText :
            SharedProps.selectedPalette.text
        text: simpleTextField.text
    }

    MouseArea {
        id: fieldClick
        anchors.fill: parent
        onClicked: {
            simpleTextField.clicked();
            // qmllint disable unqualified
            mobileTextField.open(simpleTextField.dialogTitle, simpleTextField.text, simpleTextField.placeholder, simpleTextField.inputRexExp, null, simpleTextField);
            // qmllint enable unqualified
        }
    }
}
