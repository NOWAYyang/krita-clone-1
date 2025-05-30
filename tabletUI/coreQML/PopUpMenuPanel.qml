/* Krita - PopUpMenuPanel.qml
 *
 * SPDX-FileCopyrightText: 2025 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

pragma ComponentBehavior: Bound
import QtQuick
import "../coreQML"

Rectangle {
    id: popUpMenuPanel
    z: 1000
    visible: false
    color: SharedProps.selectedPalette.base
    border.color: SharedProps.selectedPalette.accent
    border.width: SharedProps.defaultBorderWidth
    width: SharedProps.buttonSize * 5
    height: Math.min(menuListView.childrenRect.height + SharedProps.margins * 2,
                     maxHeight)

    property int maxHeight: 640 // default value, override as needed

    onActiveFocusChanged: {
        if(activeFocus) {
            visible = true;
        } else {
            visible = false;
        }
    }

    MouseArea {
        anchors.fill: parent
        onWheel: (wheel)=> wheel.accepted = true;
    }

    property ListModel menuModel: ListModel {}
    property var menuFunctions: {}

    ListView {
        id: menuListView
        anchors.fill: parent
        anchors.topMargin: SharedProps.margins
        anchors.bottomMargin: SharedProps.margins
        clip: true
        model: popUpMenuPanel.menuModel

        delegate: Rectangle {
            id: listItem
            required property bool isSpacer
            required property string text
            required property string trigger

            width: menuListView.width
            height: isSpacer ? SharedProps.defaultBorderWidth : SharedProps.buttonSize
            color: isSpacer || menuClick.pressed ? SharedProps.selectedPalette.accent :
                "transparent"

            MouseArea {
                id: menuClick
                anchors.fill: parent
                enabled: !listItem.isSpacer
                onClicked: {
                    popUpMenuPanel.menuFunctions[listItem.trigger]();
                }
            }

            DefaultLabel {
                visible: !listItem.isSpacer
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: SharedProps.margins
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                text: listItem.text
            }
        }
    }
}

