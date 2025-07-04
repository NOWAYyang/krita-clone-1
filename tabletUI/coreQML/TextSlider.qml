/* Krita - TextSlider.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls.Basic

Slider {
    id: control
    focusPolicy: Qt.NoFocus
    stepSize: 1
    height: SharedProps.buttonSize
    opacity: enabled ? 1 : 0.3

    property point controlPosition: Qt.point(0, 0)
    readonly property Item rootItem: Window.contentItem

    onPressedChanged: {
        if(pressed) {
            showTopText();
        } else {
            hideTopText();
        }
    }

    function showTopText() {
        controlPosition = control.mapToItem(rootItem, 0, 0);
        valuePopUp.parent = Window.contentItem;
        // put the valuePopUp on top of all other items
        for(var i=0; i < Window.contentItem.children.length; i++) {
            var itemZ = Window.contentItem.children[i].z;
            valuePopUp.z = Math.max(valuePopUp.z, itemZ);
        }
        control.forceActiveFocus();
    }

    function hideTopText() {
        valuePopUp.parent = control;
        controlPosition = Qt.point(0, 0);
        valuePopUp.z = 0;
    }

    property string text: control.value
    property int margins: availableHeight * 0.1

    handle: Item {
        x: control.visualPosition * (control.width - width)
        y: control.topPadding + control.availableHeight * 0.5 - height * 0.5
        width: 0
    }

    background: Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: control.width
        height: control.height
        color: SharedProps.selectedPalette.base

        Text {
            id: bottomText
            visible: !control.pressed
            text: control.text
            width: control.width - control.margins * 4
            height: control.height - control.margins * 2
            x: control.margins * 2
            y: control.margins
            color: SharedProps.selectedPalette.text
            font.pixelSize: height * 0.5
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            fontSizeMode: Text.Fit
            elide: Text.ElideRight
        }

        Rectangle {
            width: control.handle.x
            height: parent.height
            color: SharedProps.selectedPalette.highlight
            clip: true

            Text {
                visible: !control.pressed
                text: control.text
                width: bottomText.width
                height: bottomText.height
                x: control.margins * 2
                y: control.margins
                color: SharedProps.selectedPalette.highlightedText
                font.pixelSize: height * 0.5
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                fontSizeMode: Text.Fit
                elide: Text.ElideRight
            }
        }
    }

    Rectangle {
        anchors.fill: control.background
        border.width: SharedProps.defaultBorderWidth
        border.color: SharedProps.selectedPalette.accent
        color: "#00000000"
    }

    // pop-up to show the value, useful when sliding with finger hiding the label
    Rectangle {
        id: valuePopUp
        x: control.controlPosition.x
        y: control.controlPosition.y - height + SharedProps.defaultBorderWidth
        width: control.width
        height: SharedProps.buttonSize
        color: SharedProps.selectedPalette.alternateBase
        border.width: SharedProps.defaultBorderWidth
        border.color: SharedProps.selectedPalette.accent
        visible: control.pressed

        DefaultLabel {
            width: bottomText.width
            height: bottomText.height
            font.pixelSize: height * 0.5
            anchors.centerIn: parent
            text: control.text
        }
    }
}
