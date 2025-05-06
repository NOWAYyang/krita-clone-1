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
    property string icon
    property string text
    property bool mirrorIcon: false
    property bool checked: false
    height: SharedProps.buttonSize

    MouseArea {
        id: controlMouse
        anchors.fill: parent
        onClicked: {
            checked = true;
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
        id: iconArea
        width: control.height
        height: control.height
        radius: SharedProps.defaultRadius
        color: control.checked ? SharedProps.selectedPalette.highlight :
            (controlMouse.pressed ? SharedProps.selectedPalette.accent :
            SharedProps.selectedPalette.base)

        Image {
            anchors.fill: parent
            anchors.margins: SharedProps.smallMargins
            sourceSize.width: width
            sourceSize.height: height
            source: control.icon
            mirror: control.mirrorIcon
        }
    }

    Text {
        anchors {
            left: iconArea.right
            right: parent.right
            margins: SharedProps.smallMargins
            verticalCenter: parent.verticalCenter
        }
        height: SharedProps.labelSize
        font.pixelSize: height
        text: control.text
        color: control.checked ? SharedProps.selectedPalette.highlightedText : SharedProps.selectedPalette.text
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        fontSizeMode: Text.Fit
        elide: Text.ElideRight
    }
}

