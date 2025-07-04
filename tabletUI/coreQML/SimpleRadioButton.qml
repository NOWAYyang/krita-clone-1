/* Krita - IconRadioButton.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

// Reimplement a radio button as it's easier to really customize its look.

Item {
    id: control
    property string text
    property bool checked: false
    height: SharedProps.buttonSize
    width: outlineRect.width + buttonLabel.width + SharedProps.smallMargins
    opacity: control.enabled ? 1 : 0.3

    MouseArea {
        id: controlMouse
        anchors.fill: parent
        onClicked: {
            control.checked = true;
            var parentItem = control.parent
            for(var i = 0; i < parentItem.children.length; i++) {
                var child = parentItem.children[i];
                if(child != control) {
                    child.checked = false;
                }
            }
        }
    }

    Rectangle {
        id: outlineRect
        width: control.height - SharedProps.margins * 2
        height: width
        anchors.verticalCenter: parent.verticalCenter
        color: "transparent"
        border.width: SharedProps.defaultBorderWidth
        border.color: SharedProps.selectedPalette.text
    }

    Rectangle {
        id: checkedRect
        visible: control.checked
        opacity: outlineRect.opacity
        anchors.fill: outlineRect
        anchors.margins: SharedProps.defaultBorderWidth * 2
        color: SharedProps.selectedPalette.text
    }

    DefaultLabel {
        id: buttonLabel
        anchors {
            left: outlineRect.right
            margins: SharedProps.smallMargins
            verticalCenter: parent.verticalCenter
        }
        text: control.text
        color: control.checked ? SharedProps.selectedPalette.highlightedText :
                                    SharedProps.selectedPalette.text
        horizontalAlignment: Text.AlignLeft
    }
}

