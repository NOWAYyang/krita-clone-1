/* Krita - MultiLineField.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Rectangle {
    id: multiLineTextField
    width: parent.width
    height: Math.max(SharedProps.buttonSize, textLabel.height + 2 * SharedProps.smallMargins)
    color: fieldClick.pressed ? SharedProps.selectedPalette.accent :
        SharedProps.selectedPalette.alternateBase
    border.width: SharedProps.defaultBorderWidth
    border.color: SharedProps.selectedPalette.accent

    property string text: ""
    property alias textLabel: textLabel.text // Customize displayed text with textLabel
    property string dialogTitle: ""
    property string placeholder: ""
    property string inputRexExp: ""

    Text {
        id: textLabel
        anchors {
            left: parent.left
            right: parent.right
            margins: SharedProps.smallMargins
            verticalCenter: parent.verticalCenter
        }
        color: fieldClick.pressed ? SharedProps.selectedPalette.highlightedText :
            SharedProps.selectedPalette.text
        text: multiLineTextField.text
        font.pixelSize: SharedProps.labelHeight * 0.7
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        id: fieldClick
        anchors.fill: parent
        onClicked: {
            // qmllint disable unqualified
            mobileTextArea.open(multiLineTextField.dialogTitle, multiLineTextField.text, multiLineTextField.placeholder, null, multiLineTextField)
            // qmllint enable unqualified
        }
    }
}
